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

class FantasyPickTeamScreen extends ConsumerStatefulWidget {
  const FantasyPickTeamScreen({super.key});

  @override
  ConsumerState<FantasyPickTeamScreen> createState() =>
      _FantasyPickTeamScreenState();
}

class _FantasyPickTeamScreenState extends ConsumerState<FantasyPickTeamScreen> {
  PlayerPosition? position;

  @override
  Widget build(BuildContext context) {
    final provider = ref.watch(fantasyProvider);
    final players = provider.players.where(
      (player) => position == null || player.position == position,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Your Team'),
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
            'BUILD YOUR SQUAD',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Selected ${provider.team.playerIds.length}/${FantasyProvider.squadSize}'
            '  •  Budget ${provider.remainingBudget.toStringAsFixed(1)}',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          FantasySyncNotice(
            provider: provider,
            onLogin: () => context.go('/login'),
          ),
          const SizedBox(height: 18),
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
          const SizedBox(height: 18),
          if (provider.isLoadingPlayers)
            const Center(child: CircularProgressIndicator())
          else if (provider.playersError != null)
            ApiErrorState(
              error: provider.playersError!,
              onRetry: () => ref.invalidate(fantasyCatalogProvider),
            )
          else if (players.isEmpty)
            const EmptyState(
              icon: Icons.person_search,
              title: 'No players available',
              description: 'Pemain akan muncul setelah data Fantasy dimuat.',
            )
          else
            ...players.map((player) {
              final selected = provider.team.playerIds.contains(player.id);
              return FantasyPlayerCard(
                player: player,
                selected: selected,
                onTap: provider.isLoadingTeam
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
    return ChoiceChip(
      label: Text(label),
      selected: position == value,
      onSelected: (_) => setState(() => position = value),
    );
  }

  void _togglePlayer(FantasyPlayer player, bool selected) {
    final message = selected
        ? _removePlayer(player)
        : ref.read(fantasyProvider).addPlayer(player);
    if (message != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String? _removePlayer(FantasyPlayer player) {
    ref.read(fantasyProvider).removePlayer(player.id);
    return null;
  }
}
