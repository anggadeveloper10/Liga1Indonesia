import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../model/api/club.dart';
import '../../providers/app_settings_provider.dart';
import '../../providers/api_providers.dart';
import '../../widgets/api_error_state.dart';
import '../../widgets/empty_state.dart';

class ClubsScreen extends ConsumerStatefulWidget {
  const ClubsScreen({super.key, this.favoritesOnly = false});

  final bool favoritesOnly;

  @override
  ConsumerState<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends ConsumerState<ClubsScreen> {
  final searchController = TextEditingController();
  String? selectedCompetitionId;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final competitions = ref.watch(competitionsProvider);
    final settings = ref.watch(appSettingsProvider);
    final filter = (
      competitionId: selectedCompetitionId,
      search: searchController.text.trim().isEmpty
          ? null
          : searchController.text.trim(),
    );
    final clubs = ref.watch(clubsProvider(filter));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Clubs',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () {
              ref.invalidate(competitionsProvider);
              ref.invalidate(clubsProvider(filter));
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'THE TEAMS',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore Clubs',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Kenali klub sepak bola Indonesia.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari nama klub...',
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
          SizedBox(
            height: 40,
            child: competitions.when(
              loading: () => const Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              error: (error, _) => Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Filter kompetisi tidak tersedia: $error',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
              data: (items) => ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _competitionChip('All', null),
                  ...items.map(
                    (competition) =>
                        _competitionChip(competition.name, competition.id),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          clubs.when(
            loading: () => const Padding(
              padding: EdgeInsets.only(top: 36),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => ApiErrorState(
              error: error,
              onRetry: () => ref.invalidate(clubsProvider(filter)),
            ),
            data: (items) {
              final visibleItems = widget.favoritesOnly
                  ? items
                        .where(
                          (club) => settings.favoriteClubIds.contains(club.id),
                        )
                        .toList()
                  : items;
              if (visibleItems.isEmpty) {
                return EmptyState(
                  icon: widget.favoritesOnly
                      ? Icons.favorite_border
                      : Icons.shield_outlined,
                  title: widget.favoritesOnly
                      ? 'Belum ada klub favorit'
                      : 'Belum ada data klub',
                  description: widget.favoritesOnly
                      ? 'Tambahkan klub melalui ikon bintang di daftar klub.'
                      : 'Klub akan muncul setelah data kompetisi tersedia di server.',
                );
              }
              return Column(
                children: visibleItems
                    .map(
                      (club) => _clubTile(
                        club,
                        settings.favoriteClubIds.contains(club.id),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _competitionChip(String label, String? competitionId) {
    final selected = selectedCompetitionId == competitionId;
    return Padding(
      padding: const EdgeInsets.only(right: 9),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() {
          selectedCompetitionId = competitionId;
        }),
        selectedColor: AppTheme.primary,
        backgroundColor: AppTheme.surface,
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
        side: BorderSide.none,
      ),
    );
  }

  Widget _clubTile(Club club, bool isFavorite) {
    return Card(
      color: AppTheme.surface,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.surfaceLight,
          foregroundImage: club.logoUrl == null
              ? null
              : NetworkImage(club.logoUrl!),
          child: club.logoUrl == null
              ? const Icon(Icons.shield_outlined, color: AppTheme.primary)
              : null,
        ),
        title: Text(
          club.name,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            if (club.city != null && club.city!.isNotEmpty) club.city!,
            if (club.competitionName != null) club.competitionName!,
            if (club.season != null && club.season!.isNotEmpty) club.season!,
          ].join(' • '),
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
        ),
        trailing: IconButton(
          tooltip: isFavorite
              ? 'Hapus dari klub favorit'
              : 'Tambahkan ke klub favorit',
          onPressed: () => _toggleFavorite(club),
          icon: Icon(
            isFavorite ? Icons.star : Icons.star_border,
            color: AppTheme.primary,
          ),
        ),
      ),
    );
  }

  Future<void> _toggleFavorite(Club club) async {
    try {
      await ref.read(appSettingsProvider).toggleFavoriteClub(club.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan klub favorit: $error')),
      );
    }
  }
}
