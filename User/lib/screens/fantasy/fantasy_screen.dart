import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';

class FantasyScreen extends StatelessWidget {
  const FantasyScreen({super.key});

  Widget featureCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required String route,
  }) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppTheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fantasy',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/fantasy/leagues'),
            icon: const Icon(Icons.emoji_events_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'YOUR FOOTBALL JOURNEY',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Build Your Dream Team',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Jadilah manajer terbaik di Liga Indonesia Fantasy.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 25),

          // GAMEWEEK CARD
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF087F56),
                  Color(0xFF064D3B),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CURRENT GAMEWEEK',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'Belum dimulai',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Jadwal gameweek akan mengikuti kalender kompetisi resmi.',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // POINTS
          Row(
            children: [
              _statCard('TOTAL POINTS', '--'),
              const SizedBox(width: 12),
              _statCard('OVERALL RANK', '--'),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            'FANTASY FEATURES',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 15),

          featureCard(
            context: context,
            title: 'My Fantasy Team',
            subtitle: 'Susun starting XI dan pemain cadangan',
            icon: Icons.groups,
            route: '/fantasy/team',
          ),
          const SizedBox(height: 12),

          featureCard(
            context: context,
            title: 'Player Market',
            subtitle: 'Cari dan pilih pemain terbaik',
            icon: Icons.storefront,
            route: '/fantasy/market',
          ),
          const SizedBox(height: 12),

          featureCard(
            context: context,
            title: 'Transfers',
            subtitle: 'Kelola transfer dan budget tim',
            icon: Icons.swap_horiz,
            route: '/fantasy/transfers',
          ),
          const SizedBox(height: 12),

          featureCard(
            context: context,
            title: 'Points & History',
            subtitle: 'Lihat perolehan poin setiap gameweek',
            icon: Icons.analytics_outlined,
            route: '/fantasy/points',
          ),
          const SizedBox(height: 12),

          featureCard(
            context: context,
            title: 'Fantasy Leagues',
            subtitle: 'Bersaing bersama teman',
            icon: Icons.emoji_events_outlined,
            route: '/fantasy/leagues',
          ),
        ],
      ),
    );
  }

  static Widget _statCard(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
