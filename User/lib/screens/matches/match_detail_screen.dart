import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';

class MatchDetailScreen extends StatelessWidget {
  final String matchId;

  const MatchDetailScreen({
    super.key,
    required this.matchId,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Match Centre'),
        ),
        body: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    'LIGA INDONESIA',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Icon(
                              Icons.shield,
                              size: 48,
                              color: AppTheme.primary,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Home Team',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'VS',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Icon(
                              Icons.shield,
                              size: 48,
                              color: AppTheme.primary,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Away Team',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Detail pertandingan akan tersedia setelah data API dimuat.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const TabBar(
              tabs: [
                Tab(text: 'Overview'),
                Tab(text: 'Stats'),
                Tab(text: 'Lineups'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  EmptyState(
                    icon: Icons.event,
                    title: 'Match information unavailable',
                    description: 'Match ID: $matchId',
                  ),
                  const EmptyState(
                    icon: Icons.analytics_outlined,
                    title: 'Statistics unavailable',
                    description:
                        'Statistik pertandingan akan ditampilkan dari API.',
                  ),
                  const EmptyState(
                    icon: Icons.groups_outlined,
                    title: 'Lineups unavailable',
                    description:
                        'Susunan pemain akan tersedia ketika data pertandingan dimuat.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
