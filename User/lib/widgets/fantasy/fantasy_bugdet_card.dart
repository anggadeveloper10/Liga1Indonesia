import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class FantasyBudgetCard extends StatelessWidget {
  final double remainingBudget;
  final double teamValue;
  final int playerCount;
  final int maxPlayers;

  const FantasyBudgetCard({
    super.key,
    required this.remainingBudget,
    required this.teamValue,
    required this.playerCount,
    this.maxPlayers = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _BudgetValue(title: 'TEAM VALUE', value: teamValue),
          _BudgetValue(title: 'REMAINING', value: remainingBudget),
          Column(
            children: [
              const Text(
                'PLAYERS',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$playerCount/$maxPlayers',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetValue extends StatelessWidget {
  final String title;
  final double value;

  const _BudgetValue({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value.toStringAsFixed(1),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
