import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/fantasy/fantasy_provider.dart';
import '../../widgets/empty_state.dart';

class FantasyLeagueDetailScreen extends ConsumerWidget {
  final String leagueId;

  const FantasyLeagueDetailScreen({super.key, required this.leagueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final league = ref.watch(fantasyProvider).leagueById(leagueId);

    return Scaffold(
      appBar: AppBar(title: const Text('League Details')),
      body: league == null
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: EmptyState(
                icon: Icons.emoji_events_outlined,
                title: 'League not found',
                description:
                    'League ini tidak tersedia di data Fantasy saat ini.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        league.isPrivate ? 'PRIVATE LEAGUE' : 'PUBLIC LEAGUE',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        league.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('Members: ${league.memberCount}'),
                      const SizedBox(height: 8),
                      Text('Your points: ${league.totalPoints}'),
                      if (league.rank != null) ...[
                        const SizedBox(height: 8),
                        Text('Your rank: ${league.rank}'),
                      ],
                      if (league.inviteCode != null) ...[
                        const SizedBox(height: 8),
                        Text('Invite code: ${league.inviteCode}'),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
