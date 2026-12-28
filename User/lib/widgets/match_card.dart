import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class MatchCard extends StatelessWidget {
  final String homeTeam;
  final String awayTeam;
  final String homeLogo;
  final String awayLogo;
  final String time;
  final String status;
  final int? homeScore;
  final int? awayScore;
  final VoidCallback? onTap;

  const MatchCard({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogo = '',
    this.awayLogo = '',
    required this.time,
    this.status = 'UPCOMING',
    this.homeScore,
    this.awayScore,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLive = status == 'LIVE';
    final isFinished = status == 'FINISHED';

    Widget team(String name, String logo) {
      return Expanded(
        child: Column(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppTheme.surfaceLight,
              child: logo.isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        logo,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.shield),
                      ),
                    )
                  : const Icon(
                      Icons.shield,
                      color: AppTheme.primary,
                    ),
            ),
            const SizedBox(height: 9),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLive)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (isLive) const SizedBox(width: 6),
                Text(
                  isLive
                      ? 'LIVE'
                      : isFinished
                          ? 'FULL TIME'
                          : 'UPCOMING',
                  style: TextStyle(
                    color: isLive ? Colors.redAccent : AppTheme.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 9,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  time,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                team(homeTeam, homeLogo),
                Column(
                  children: [
                    Text(
                      homeScore != null && awayScore != null
                          ? '$homeScore - $awayScore'
                          : 'VS',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'LIGA INDONESIA',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
                team(awayTeam, awayLogo),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
