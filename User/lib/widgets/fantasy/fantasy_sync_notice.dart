import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/fantasy/fantasy_provider.dart';
import '../api_error_state.dart';

class FantasySyncNotice extends StatelessWidget {
  final FantasyProvider provider;
  final VoidCallback onLogin;

  const FantasySyncNotice({
    super.key,
    required this.provider,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.isLoadingTeam) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text(
              'Memuat skuad dari akun...',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ],
        ),
      );
    }

    final error = provider.teamSyncError;
    if (error != null) {
      return ApiErrorState(
        error: error,
        onRetry: provider.retryTeamSync,
      );
    }

    if (provider.isSavingTeam) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text(
              'Menyimpan skuad...',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
            ),
          ],
        ),
      );
    }

    if (!provider.isSignedIn) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: TextButton.icon(
          onPressed: onLogin,
          icon: const Icon(Icons.cloud_upload_outlined),
          label: const Text('Login untuk menyimpan skuad ke akun'),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
