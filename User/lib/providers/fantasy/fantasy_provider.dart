import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/liga_api_client.dart';
import '../../model/fantasy/fantasy_league.dart';
import '../../model/fantasy/fantasy_player.dart';
import '../../model/fantasy/fantasy_team.dart';
import '../api_providers.dart';
import '../auth_provider.dart';

final fantasyProvider = ChangeNotifierProvider<FantasyProvider>((ref) {
  final provider = FantasyProvider(api: ref.watch(ligaApiClientProvider));
  ref.listen(fantasyCatalogProvider, (_, next) {
    next.when(
      data: provider.setPlayers,
      error: (error, _) => provider.setPlayersError(error),
      loading: provider.setPlayersLoading,
    );
  }, fireImmediately: true);
  ref.listen(
    authProvider,
    (_, next) => provider.setSignedInUser(next.user?.id),
    fireImmediately: true,
  );
  return provider;
});

class FantasyProvider extends ChangeNotifier {
  static const double startingBudget = 100;
  static const int squadSize = 15;
  static const Map<PlayerPosition, int> positionLimits = {
    PlayerPosition.goalkeeper: 2,
    PlayerPosition.defender: 5,
    PlayerPosition.midfielder: 5,
    PlayerPosition.forward: 3,
  };
  static const Set<String> formations = {'4-4-2', '4-3-3', '3-5-2', '3-4-3'};

  FantasyProvider({required LigaApiClient api}) : _api = api;

  final LigaApiClient _api;
  List<FantasyPlayer> _players = const [];
  List<FantasyLeague> _leagues = const [];
  bool _isLoadingPlayers = true;
  Object? _playersError;
  bool _isLoadingTeam = false;
  bool _isSavingTeam = false;
  Object? _teamSyncError;
  String? _activeUserId;
  int _sessionVersion = 0;
  bool _lastSyncWasSave = false;
  Future<void> _pendingSave = Future<void>.value();
  FantasyTeam _team = const FantasyTeam(id: 'my-team', name: 'My Team');

  List<FantasyPlayer> get players => List.unmodifiable(_players);
  List<FantasyLeague> get leagues => List.unmodifiable(_leagues);
  bool get isLoadingPlayers => _isLoadingPlayers;
  Object? get playersError => _playersError;
  bool get isLoadingTeam => _isLoadingTeam;
  bool get isSavingTeam => _isSavingTeam;
  Object? get teamSyncError => _teamSyncError;
  bool get isSignedIn => _activeUserId != null;
  FantasyTeam get team => _team;

  List<FantasyPlayer> get selectedPlayers {
    final selectedIds = _team.playerIds.toSet();
    return _players.where((player) => selectedIds.contains(player.id)).toList();
  }

  double get teamValue =>
      selectedPlayers.fold(0, (total, player) => total + player.price);

  double get remainingBudget => startingBudget - teamValue;

  FantasyPlayer? playerById(String id) {
    for (final player in _players) {
      if (player.id == id) return player;
    }
    return null;
  }

  FantasyLeague? leagueById(String id) {
    for (final league in _leagues) {
      if (league.id == id) return league;
    }
    return null;
  }

  void setPlayers(Iterable<FantasyPlayer> players) {
    _players = List.unmodifiable(players);
    _isLoadingPlayers = false;
    _playersError = null;
    notifyListeners();
  }

  void setPlayersLoading() {
    _isLoadingPlayers = true;
    _playersError = null;
    notifyListeners();
  }

  void setPlayersError(Object error) {
    _isLoadingPlayers = false;
    _playersError = error;
    notifyListeners();
  }

  void setLeagues(Iterable<FantasyLeague> leagues) {
    _leagues = List.unmodifiable(leagues);
    notifyListeners();
  }

  void setSignedInUser(String? userId) {
    if (_activeUserId == userId) return;

    _activeUserId = userId;
    final sessionVersion = ++_sessionVersion;
    _teamSyncError = null;
    _team = const FantasyTeam(id: 'my-team', name: 'My Team');
    _isLoadingTeam = userId != null;
    _isSavingTeam = false;
    notifyListeners();

    if (userId != null) {
      unawaited(_loadTeam(userId, sessionVersion));
    }
  }

  Future<void> retryTeamSync() async {
    final userId = _activeUserId;
    if (userId == null || _isLoadingTeam) return;
    if (_lastSyncWasSave) {
      _teamSyncError = null;
      notifyListeners();
      _scheduleSave();
      return;
    }
    final sessionVersion = ++_sessionVersion;
    _isLoadingTeam = true;
    _teamSyncError = null;
    notifyListeners();
    await _loadTeam(userId, sessionVersion);
  }

  Future<void> _loadTeam(String userId, int sessionVersion) async {
    try {
      final remoteTeam = await _api.getFantasyTeam();
      if (_activeUserId == userId && _sessionVersion == sessionVersion) {
        _team = remoteTeam;
        _teamSyncError = null;
        _lastSyncWasSave = false;
      }
    } catch (error) {
      if (_activeUserId == userId && _sessionVersion == sessionVersion) {
        _teamSyncError = error;
        _lastSyncWasSave = false;
      }
    } finally {
      if (_activeUserId == userId && _sessionVersion == sessionVersion) {
        _isLoadingTeam = false;
        notifyListeners();
      }
    }
  }

  String? addPlayer(FantasyPlayer player) {
    if (_isLoadingTeam) return 'Wait for your saved squad to finish loading.';
    if (_isLoadingPlayers || _playersError != null) {
      return 'Wait for the player list to finish loading.';
    }
    if (_team.playerIds.contains(player.id)) {
      return '${player.name} is already in your squad.';
    }
    if (_team.playerIds.length >= squadSize) {
      return 'Your squad already has $squadSize players.';
    }
    final positionCount = selectedPlayers
        .where((selected) => selected.position == player.position)
        .length;
    if (positionCount >= positionLimits[player.position]!) {
      return 'Your squad has reached the limit for ${player.positionLabel}.';
    }
    final clubCount = selectedPlayers
        .where((selected) => selected.clubId == player.clubId)
        .length;
    if (clubCount >= 3) {
      return 'Your squad can contain at most 3 players from one club.';
    }
    if (teamValue + player.price > startingBudget) {
      return 'There is not enough budget to select ${player.name}.';
    }

    _team = _team.copyWith(playerIds: [..._team.playerIds, player.id]);
    notifyListeners();
    _scheduleSave();
    return null;
  }

  void removePlayer(String playerId) {
    if (_isLoadingTeam) return;
    if (!_team.playerIds.contains(playerId)) return;
    _team = _team.copyWith(
      playerIds: _team.playerIds.where((id) => id != playerId).toList(),
    );
    notifyListeners();
    _scheduleSave();
  }

  String? setFormation(String formation) {
    if (_isLoadingTeam) return 'Wait for your saved squad to finish loading.';
    if (!formations.contains(formation)) {
      return 'That formation is not supported.';
    }
    _team = _team.copyWith(formation: formation);
    notifyListeners();
    _scheduleSave();
    return null;
  }

  void setTeam(FantasyTeam team) {
    _team = team;
    notifyListeners();
    _scheduleSave();
  }

  void _scheduleSave() {
    final userId = _activeUserId;
    if (userId == null || _isLoadingTeam) return;
    final sessionVersion = _sessionVersion;
    final snapshot = _team;

    _pendingSave = _pendingSave.catchError((_) {}).then((_) async {
      if (_activeUserId != userId || _sessionVersion != sessionVersion) return;
      _isSavingTeam = true;
      _teamSyncError = null;
      notifyListeners();

      try {
        final savedTeam = await _api.updateFantasyTeam(snapshot);
        if (_activeUserId == userId &&
            _sessionVersion == sessionVersion &&
            _sameTeam(_team, snapshot)) {
          _team = savedTeam;
          _lastSyncWasSave = false;
        }
      } catch (error) {
        if (_activeUserId == userId && _sessionVersion == sessionVersion) {
          _teamSyncError = error;
          _lastSyncWasSave = true;
        }
      } finally {
        if (_activeUserId == userId && _sessionVersion == sessionVersion) {
          _isSavingTeam = false;
          notifyListeners();
        }
      }
    });
  }

  bool _sameTeam(FantasyTeam first, FantasyTeam second) {
    if (first.name != second.name ||
        first.formation != second.formation ||
        first.playerIds.length != second.playerIds.length) {
      return false;
    }
    for (var index = 0; index < first.playerIds.length; index++) {
      if (first.playerIds[index] != second.playerIds[index]) return false;
    }
    return true;
  }
}
