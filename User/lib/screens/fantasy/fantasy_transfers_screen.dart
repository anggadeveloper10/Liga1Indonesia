import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/empty_state.dart';

class FantasyTransfersScreen extends StatelessWidget {
  const FantasyTransfersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transfers'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TRANSFER STATUS',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _TransferStat(
                      title: 'FREE TRANSFERS',
                      value: '--',
                    ),
                    _TransferStat(
                      title: 'TRANSFER COST',
                      value: '--',
                    ),
                    _TransferStat(
                      title: 'BUDGET',
                      value: '--',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'TRANSFER HISTORY',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 15),
          const EmptyState(
            icon: Icons.swap_horiz,
            title: 'No transfers yet',
            description:
                'Riwayat transfer akan tampil setelah kamu memiliki Fantasy Team.',
          ),
          const SizedBox(height: 25),
          const Text(
            'TRANSFER RULES',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            '• Setiap transfer harus mengikuti batas transfer gameweek.\n'
            '• Harga pemain mengikuti nilai pasar Fantasy.\n'
            '• Transfer tambahan dapat dikenakan pengurangan poin.\n'
            '• Perubahan skuad mengikuti deadline gameweek.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              height: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransferStat extends StatelessWidget {
  final String title;
  final String value;

  const _TransferStat({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 8,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
      ],
    );
  }
}
