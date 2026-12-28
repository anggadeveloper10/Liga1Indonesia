import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/fantasy/fantasy_provider.dart';
import '../../widgets/empty_state.dart';

class FantasyPlayerDetailScreen extends ConsumerWidget {
  final String playerId;

  const FantasyPlayerDetailScreen({super.key, required this.playerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(fantasyProvider).playerById(playerId);

    return Scaffold(
      appBar: AppBar(title: const Text('Player Details')),
      body: player == null
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: EmptyState(
                icon: Icons.person_off_outlined,
                title: 'Player not found',
                description: 'Pemain ini tidak tersedia di market Fantasy.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppTheme.surface,
                  foregroundImage: player.photoUrl == null
                      ? null
                      : NetworkImage(player.photoUrl!),
                  child: player.photoUrl == null
                      ? const Icon(
                          Icons.person_outline,
                          color: AppTheme.primary,
                          size: 42,
                        )
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  player.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${player.positionLabel} • ${player.clubName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 24),
                _stat('Price', player.price.toStringAsFixed(1)),
                _stat('Total points', '${player.totalPoints}'),
                _stat('Goals', '${player.goals}'),
                _stat('Assists', '${player.assists}'),
                _stat('Clean sheets', '${player.cleanSheets}'),
              ],
            ),
    );
  }

  Widget _stat(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
