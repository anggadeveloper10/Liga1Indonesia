import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appSettingsProvider = ChangeNotifierProvider<AppSettings>((ref) {
  return AppSettings();
});

class AppSettings extends ChangeNotifier {
  AppSettings() {
    _preferences = SharedPreferences.getInstance();
    _ready = _load();
  }

  static const _notificationsKey = 'notifications_enabled';
  static const _darkModeKey = 'dark_mode_enabled';
  static const _favoriteClubsKey = 'favorite_club_ids';

  late final Future<SharedPreferences> _preferences;
  late final Future<void> _ready;
  bool _notificationsEnabled = true;
  bool _isDarkMode = true;
  final Set<String> _favoriteClubIds = {};
  String? _errorMessage;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get isDarkMode => _isDarkMode;
  Set<String> get favoriteClubIds => Set.unmodifiable(_favoriteClubIds);
  String? get errorMessage => _errorMessage;

  Future<void> _load() async {
    try {
      final preferences = await _preferences;
      _notificationsEnabled =
          preferences.getBool(_notificationsKey) ?? _notificationsEnabled;
      _isDarkMode = preferences.getBool(_darkModeKey) ?? _isDarkMode;
      _favoriteClubIds.addAll(
        preferences.getStringList(_favoriteClubsKey) ?? const [],
      );
    } catch (error) {
      _errorMessage = 'Gagal memuat preferensi: $error';
    }
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    await _ready;
    final preferences = await _preferences;
    if (!await preferences.setBool(_notificationsKey, value)) {
      throw StateError('Preferensi notifikasi tidak berhasil disimpan.');
    }
    _notificationsEnabled = value;
    notifyListeners();
  }

  Future<void> toggleThemeMode() async {
    await _ready;
    final preferences = await _preferences;
    final value = !_isDarkMode;
    if (!await preferences.setBool(_darkModeKey, value)) {
      throw StateError('Preferensi tema tidak berhasil disimpan.');
    }
    _isDarkMode = value;
    notifyListeners();
  }

  Future<void> toggleFavoriteClub(String clubId) async {
    await _ready;
    final preferences = await _preferences;
    final updatedIds = Set<String>.from(_favoriteClubIds);
    if (!updatedIds.add(clubId)) updatedIds.remove(clubId);
    if (!await preferences.setStringList(
      _favoriteClubsKey,
      updatedIds.toList(),
    )) {
      throw StateError('Klub favorit tidak berhasil disimpan.');
    }
    _favoriteClubIds
      ..clear()
      ..addAll(updatedIds);
    notifyListeners();
  }
}
