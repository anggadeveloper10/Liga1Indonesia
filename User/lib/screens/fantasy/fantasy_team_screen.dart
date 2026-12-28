import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/api_providers.dart';
import '../../providers/fantasy/fantasy_provider.dart';
import '../../widgets/api_error_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fantasy/fantasy_bugdet_card.dart';
import '../../widgets/fantasy/fantasy_pitch.dart';
import '../../widgets/fantasy/fantasy_player_card.dart';
import '../../widgets/fantasy/fantasy_sync_notice.dart';

class FantasyTeamScreen extends ConsumerWidget {
  const FantasyTeamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fantasy = ref.watch(fantasyProvider);
    final team = fantasy.team;
    final players = fantasy.selectedPlayers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Fantasy Team'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang pemain',
            onPressed: () => ref.invalidate(fantasyCatalogProvider),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () => context.push('/fantasy/transfers'),
            icon: const Icon(Icons.swap_horiz),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MY SQUAD',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
              DropdownButton<String>(
                value: team.formation,
                dropdownColor: AppTheme.surface,
                underline: const SizedBox(),
                items: FantasyProvider.formations.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item, style: const TextStyle(fontSize: 12)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null && !fantasy.isLoadingTeam) {
                    ref.read(fantasyProvider).setFormation(value);
                  }
                },
              ),
            ],
          ),
          FantasySyncNotice(
            provider: fantasy,
            onLogin: () => context.go('/login'),
          ),
          const SizedBox(height: 12),

          // FOOTBALL PITCH
          FantasyPitch(
            formation: team.formation,
            players: players,
            onAddPlayer: (_) => context.push('/fantasy/pick-team'),
            onPlayerTap: (player) =>
                context.push('/fantasy/player/${player.id}'),
          ),
          const SizedBox(height: 20),
          FantasyBudgetCard(
            teamValue: fantasy.teamValue,
            remainingBudget: fantasy.remainingBudget,
            playerCount: team.playerIds.length,
          ),
          const SizedBox(height: 20),
          const Text(
            'SQUAD PLAYERS',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const SizedBox(height: 12),
          if (fantasy.isLoadingPlayers)
            const Center(child: CircularProgressIndicator())
          else if (fantasy.playersError != null)
            ApiErrorState(
              error: fantasy.playersError!,
              onRetry: () => ref.invalidate(fantasyCatalogProvider),
            )
          else if (players.isEmpty)
            const EmptyState(
              icon: Icons.groups_outlined,
              title: 'Your squad is empty',
              description: 'Pilih pemain untuk mulai menyusun tim Fantasy.',
            )
          else
            ...players.map(
              (player) => FantasyPlayerCard(
                player: player,
                onTap: () => context.push('/fantasy/player/${player.id}'),
                trailing: IconButton(
                  tooltip: 'Remove player',
                  onPressed: fantasy.isLoadingTeam
                      ? null
                      : () =>
                      ref.read(fantasyProvider).removePlayer(player.id),
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 25),
          ElevatedButton(
            onPressed: () => context.push('/fantasy/pick-team'),
            child: const Text('SELECT PLAYERS'),
          ),
        ],
      ),
    );
  }
}
