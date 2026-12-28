import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';

class FantasyPointsScreen extends StatelessWidget {
  const FantasyPointsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Points & History'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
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
                  'TOTAL FANTASY POINTS',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  '--',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Belum ada gameweek yang dihitung',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'GAMEWEEK HISTORY',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 15),
          const EmptyState(
            icon: Icons.history,
            title: 'No history available',
            description:
                'Riwayat poin akan tersedia setelah pertandingan dan perhitungan Fantasy dimulai.',
          ),
          const SizedBox(height: 25),
          const Text(
            'SCORING RULES',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _rule('Appearance', 'Poin berdasarkan menit bermain'),
          _rule('Goals', 'Poin berdasarkan posisi pemain'),
          _rule('Assists', 'Poin untuk assist terverifikasi'),
          _rule('Clean Sheet', 'Poin berdasarkan posisi pemain'),
          _rule('Bonus', 'Poin tambahan berdasarkan performa'),
          _rule('Cards', 'Pengurangan poin untuk kartu'),
          const SizedBox(height: 12),
          const Text(
            'Ketentuan skor di atas merupakan kategori aturan yang direncanakan. Nilai poin resmi perlu ditetapkan sebelum kompetisi Fantasy dimulai.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _rule(String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.stars_outlined,
            color: AppTheme.primary,
            size: 19,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            description,
            style: const TextStyle(
              fontSize: 9,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
