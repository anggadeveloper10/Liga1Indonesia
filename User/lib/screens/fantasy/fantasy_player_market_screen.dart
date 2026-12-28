import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../model/fantasy/fantasy_player.dart';
import '../../providers/api_providers.dart';
import '../../providers/fantasy/fantasy_provider.dart';
import '../../widgets/api_error_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fantasy/fantasy_player_card.dart';
import '../../widgets/fantasy/fantasy_sync_notice.dart';

class FantasyPlayerMarketScreen extends ConsumerStatefulWidget {
  const FantasyPlayerMarketScreen({super.key});

  @override
  ConsumerState<FantasyPlayerMarketScreen> createState() =>
      _FantasyPlayerMarketScreenState();
}

class _FantasyPlayerMarketScreenState
    extends ConsumerState<FantasyPlayerMarketScreen> {
  final searchController = TextEditingController();
  PlayerPosition? position;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fantasy = ref.watch(fantasyProvider);
    final search = searchController.text.trim().toLowerCase();
    final players = fantasy.players.where((player) {
      final matchesPosition = position == null || player.position == position;
      final matchesSearch =
          search.isEmpty ||
          player.name.toLowerCase().contains(search) ||
          player.clubName.toLowerCase().contains(search);
      return matchesPosition && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Player Market'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang pemain',
            onPressed: () => ref.invalidate(fantasyCatalogProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'TRANSFER MARKET',
            style: TextStyle(
              color: AppTheme.primary,
              letterSpacing: 2,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find Your Players',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search player or club...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'POSITION',
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _positionChip('All', null),
              _positionChip('GK', PlayerPosition.goalkeeper),
              _positionChip('DEF', PlayerPosition.defender),
              _positionChip('MID', PlayerPosition.midfielder),
              _positionChip('FWD', PlayerPosition.forward),
            ],
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Remaining Budget',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                Text(
                  fantasy.remainingBudget.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          FantasySyncNotice(
            provider: fantasy,
            onLogin: () => context.go('/login'),
          ),
          const SizedBox(height: 25),
          if (fantasy.isLoadingPlayers)
            const Center(child: CircularProgressIndicator())
          else if (fantasy.playersError != null)
            ApiErrorState(
              error: fantasy.playersError!,
              onRetry: () => ref.invalidate(fantasyCatalogProvider),
            )
          else if (players.isEmpty)
            const EmptyState(
              icon: Icons.person_search,
              title: 'No players available',
              description:
                  'Belum ada pemain yang cocok dengan pencarian atau filter.',
            )
          else
            ...players.map((player) {
              final selected = fantasy.team.playerIds.contains(player.id);
              return FantasyPlayerCard(
                player: player,
                selected: selected,
                onTap: fantasy.isLoadingTeam
                    ? null
                    : () => _togglePlayer(player, selected),
                trailing: Icon(
                  selected
                      ? Icons.remove_circle_outline
                      : Icons.add_circle_outline,
                  color: selected ? Colors.redAccent : AppTheme.primary,
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _positionChip(String label, PlayerPosition? value) {
    final selected = position == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => position = value),
      selectedColor: AppTheme.primary,
      backgroundColor: AppTheme.surface,
      side: BorderSide.none,
      labelStyle: TextStyle(
        color: selected ? Colors.black : Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 11,
      ),
    );
  }

  void _togglePlayer(FantasyPlayer player, bool selected) {
    final fantasy = ref.read(fantasyProvider);
    final message = selected
        ? _removePlayer(fantasy, player)
        : fantasy.addPlayer(player);
    if (message != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String? _removePlayer(FantasyProvider fantasy, FantasyPlayer player) {
    fantasy.removePlayer(player.id);
    return null;
  }
}
