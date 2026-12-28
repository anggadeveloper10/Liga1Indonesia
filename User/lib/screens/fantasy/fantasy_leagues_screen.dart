import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';

class FantasyLeaguesScreen extends StatelessWidget {
  const FantasyLeaguesScreen({super.key});

  void showCreateLeague(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Create Private League'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'League name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Pembuatan league membutuhkan backend Fantasy.',
                    ),
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void showJoinLeague(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Join Private League'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter invitation code',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Kode undangan akan diverifikasi oleh server.',
                  ),
                ),
              );
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fantasy Leagues'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'COMPETE WITH FRIENDS',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your Fantasy Community',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => showCreateLeague(context),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Create League',
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showJoinLeague(context),
                  icon: const Icon(Icons.login),
                  label: const Text(
                    'Join League',
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'MY LEAGUES',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 15),
          const EmptyState(
            icon: Icons.emoji_events_outlined,
            title: 'You have no leagues yet',
            description:
                'Buat league sendiri atau bergabung menggunakan kode undangan teman.',
          ),
          const SizedBox(height: 25),
          const Text(
            'GLOBAL RANKING',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 15),
          const EmptyState(
            icon: Icons.leaderboard,
            title: 'Ranking not available',
            description:
                'Peringkat global akan tersedia setelah musim Fantasy dimulai.',
          ),
        ],
      ),
    );
  }
}
