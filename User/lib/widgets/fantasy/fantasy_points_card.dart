import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class FantasyPointsCard extends StatelessWidget {
  final int totalPoints;
  final int gameweekPoints;
  final int? overallRank;

  const FantasyPointsCard({
    super.key,
    required this.totalPoints,
    required this.gameweekPoints,
    this.overallRank,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF087F56), Color(0xFF064D3B)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PointValue(
              label: 'TOTAL POINTS',
              value: '$totalPoints',
              large: true,
            ),
          ),
          Expanded(
            child: _PointValue(
              label: 'THIS GAMEWEEK',
              value: '$gameweekPoints',
            ),
          ),
          if (overallRank != null)
            Expanded(
              child: _PointValue(
                label: 'OVERALL RANK',
                value: '#$overallRank',
              ),
            ),
        ],
      ),
    );
  }
}

class _PointValue extends StatelessWidget {
  final String label;
  final String value;
  final bool large;

  const _PointValue({
    required this.label,
    required this.value,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 8,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: large ? 25 : 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
