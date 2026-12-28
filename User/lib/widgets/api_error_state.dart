import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'empty_state.dart';

class ApiErrorState extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const ApiErrorState({super.key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Gagal memuat data',
          description: error.toString(),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh, color: AppTheme.primary),
          label: const Text('Coba lagi'),
        ),
      ],
    );
  }
}
