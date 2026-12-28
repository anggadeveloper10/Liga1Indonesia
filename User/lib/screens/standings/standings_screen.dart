import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../model/api/standing.dart';
import '../../providers/api_providers.dart';
import '../../widgets/api_error_state.dart';
import '../../widgets/empty_state.dart';

class StandingsScreen extends ConsumerStatefulWidget {
  const StandingsScreen({super.key});

  @override
  ConsumerState<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends ConsumerState<StandingsScreen> {
  String? selectedCompetitionId;

  @override
  Widget build(BuildContext context) {
    final competitionsState = ref.watch(competitionsProvider);
    final competitions = competitionsState.valueOrNull ?? const [];
    final competitionId =
        selectedCompetitionId ??
        (competitions.isEmpty ? null : competitions.first.id);
    final standings = ref.watch(standingsProvider(competitionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Standings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () {
              ref.invalidate(competitionsProvider);
              ref.invalidate(standingsProvider(competitionId));
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'LEAGUE TABLE',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Klasemen Kompetisi',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            key: ValueKey(competitionId),
            initialValue: competitionId,
            dropdownColor: AppTheme.surface,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            items: competitions
                .map(
                  (item) => DropdownMenuItem(
                    value: item.id,
                    child: Text('${item.name} ${item.season}'),
                  ),
                )
                .toList(),
            onChanged: competitions.isEmpty
                ? null
                : (value) => setState(() => selectedCompetitionId = value),
          ),
          if (competitionsState.hasError) ...[
            const SizedBox(height: 12),
            ApiErrorState(
              error: competitionsState.error!,
              onRetry: () => ref.invalidate(competitionsProvider),
            ),
          ],
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        'CLUB',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _ColumnLabel('P'),
                    _ColumnLabel('W'),
                    _ColumnLabel('D'),
                    _ColumnLabel('L'),
                    _ColumnLabel('GD'),
                    _ColumnLabel('PTS'),
                  ],
                ),
                const Divider(height: 25),
                standings.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                  error: (error, _) => ApiErrorState(
                    error: error,
                    onRetry: () =>
                        ref.invalidate(standingsProvider(competitionId)),
                  ),
                  data: (items) => items.isEmpty
                      ? const EmptyState(
                          icon: Icons.leaderboard_outlined,
                          title: 'Data klasemen belum tersedia',
                          description:
                              'Klasemen akan tampil setelah datanya ditambahkan ke server.',
                        )
                      : Column(children: items.map(_standingRow).toList()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Keterangan',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'P: Played  •  W: Won  •  D: Drawn\nL: Lost  •  GD: Goal Difference  •  PTS: Points',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _standingRow(Standing standing) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: AppTheme.surfaceLight,
                  foregroundImage: standing.logoUrl == null
                      ? null
                      : NetworkImage(standing.logoUrl!),
                  child: standing.logoUrl == null
                      ? const Icon(
                          Icons.shield_outlined,
                          size: 15,
                          color: AppTheme.primary,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    standing.clubName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _ColumnLabel('${standing.played}'),
          _ColumnLabel('${standing.won}'),
          _ColumnLabel('${standing.drawn}'),
          _ColumnLabel('${standing.lost}'),
          _ColumnLabel('${standing.goalDifference}'),
          _ColumnLabel('${standing.points}', highlighted: true),
        ],
      ),
    );
  }
}

class _ColumnLabel extends StatelessWidget {
  final String label;
  final bool highlighted;

  const _ColumnLabel(this.label, {this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: highlighted ? AppTheme.primary : AppTheme.textSecondary,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
