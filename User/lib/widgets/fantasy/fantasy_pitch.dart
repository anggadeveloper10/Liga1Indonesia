import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../model/fantasy/fantasy_player.dart';

class FantasyPitch extends StatelessWidget {
  final String formation;
  final List<FantasyPlayer> players;
  final ValueChanged<PlayerPosition>? onAddPlayer;
  final ValueChanged<FantasyPlayer>? onPlayerTap;

  const FantasyPitch({
    super.key,
    required this.formation,
    this.players = const [],
    this.onAddPlayer,
    this.onPlayerTap,
  });

  @override
  Widget build(BuildContext context) {
    final formationRows = formation.split('-').map(int.tryParse).toList();
    if (formationRows.length != 3 || formationRows.contains(null)) {
      return const Center(child: Text('Invalid formation'));
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF176B45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          _playerRow(PlayerPosition.goalkeeper, 1),
          const SizedBox(height: 28),
          _playerRow(PlayerPosition.defender, formationRows[0]!),
          const SizedBox(height: 28),
          _playerRow(PlayerPosition.midfielder, formationRows[1]!),
          const SizedBox(height: 28),
          _playerRow(PlayerPosition.forward, formationRows[2]!),
        ],
      ),
    );
  }

  Widget _playerRow(PlayerPosition position, int slots) {
    final positionPlayers =
        players.where((player) => player.position == position).toList();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(slots, (index) {
        if (index < positionPlayers.length) {
          final player = positionPlayers[index];
          return GestureDetector(
            onTap: onPlayerTap == null ? null : () => onPlayerTap!(player),
            child: _PlayerSlot(
              label: player.name,
              subtitle: player.clubName,
              filled: true,
            ),
          );
        }
        return GestureDetector(
          onTap: onAddPlayer == null ? null : () => onAddPlayer!(position),
          child: _PlayerSlot(
            label: '+',
            subtitle: _positionLabel(position),
            filled: false,
          ),
        );
      }),
    );
  }

  String _positionLabel(PlayerPosition position) {
    switch (position) {
      case PlayerPosition.goalkeeper:
        return 'GK';
      case PlayerPosition.defender:
        return 'DEF';
      case PlayerPosition.midfielder:
        return 'MID';
      case PlayerPosition.forward:
        return 'FWD';
    }
  }
}

class _PlayerSlot extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool filled;

  const _PlayerSlot({
    required this.label,
    required this.subtitle,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70,
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: filled ? AppTheme.primary : Colors.white12,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white54),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: filled ? Colors.black : Colors.white,
                fontSize: filled ? 8 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 8, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
