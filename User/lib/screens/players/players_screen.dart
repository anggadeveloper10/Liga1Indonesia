import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../model/fantasy/fantasy_player.dart';
import '../../providers/api_providers.dart';
import '../../widgets/api_error_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/fantasy/fantasy_player_card.dart';

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});

  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  String? position;
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = (
      position: position,
      search: searchController.text.trim().isEmpty
          ? null
          : searchController.text.trim(),
    );
    final players = ref.watch(playersProvider(filter));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Players',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => ref.invalidate(playersProvider(filter)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'PLAYER DATABASE',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover Players',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari pemain...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Filter Posisi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _positionChip('All', null),
              _positionChip('Goalkeeper', 'goalkeeper'),
              _positionChip('Defender', 'defender'),
              _positionChip('Midfielder', 'midfielder'),
              _positionChip('Forward', 'forward'),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'Top Players',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 15),
          players.when(
            loading: () => const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => ApiErrorState(
              error: error,
              onRetry: () => ref.invalidate(playersProvider(filter)),
            ),
            data: (items) => items.isEmpty
                ? const EmptyState(
                    icon: Icons.person_search,
                    title: 'Data pemain belum tersedia',
                    description:
                        'Coba ubah filter atau tambahkan data pemain di server.',
                  )
                : Column(children: items.map(_playerCard).toList()),
          ),
        ],
      ),
    );
  }

  Widget _positionChip(String label, String? value) {
    final selected = position == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => position = value),
      selectedColor: AppTheme.primary,
      backgroundColor: AppTheme.surface,
      side: BorderSide.none,
      labelStyle: TextStyle(
        fontSize: 10,
        color: selected ? Colors.black : Colors.white,
      ),
    );
  }

  Widget _playerCard(FantasyPlayer player) {
    return FantasyPlayerCard(player: player);
  }
}
