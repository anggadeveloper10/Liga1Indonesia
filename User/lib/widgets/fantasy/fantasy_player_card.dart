import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../model/fantasy/fantasy_player.dart';

class FantasyPlayerCard extends StatelessWidget {
  final FantasyPlayer player;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool selected;

  const FantasyPlayerCard({
    super.key,
    required this.player,
    this.onTap,
    this.trailing,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.surface,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppTheme.surfaceLight,
          foregroundImage:
              player.photoUrl == null ? null : NetworkImage(player.photoUrl!),
          child: player.photoUrl == null
              ? const Icon(Icons.person_outline, color: AppTheme.primary)
              : null,
        ),
        title: Text(
          player.name,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${player.positionLabel}  •  ${player.clubName}',
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 10,
          ),
        ),
        trailing: trailing ??
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  player.price.toStringAsFixed(1),
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${player.totalPoints} pts${selected ? ' • Selected' : ''}',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
      ),
    );
  }
}
