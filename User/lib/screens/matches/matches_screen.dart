import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../model/api/football_match.dart';
import '../../providers/api_providers.dart';
import '../../widgets/api_error_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/match_card.dart';

class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int selectedDate = 0;
  static const _statuses = ['live', 'scheduled', 'finished'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statuses.length, vsync: this);
    _tabController.addListener(_handleTabChange);
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (!_tabController.indexIsChanging && mounted) {
      setState(() {});
    }
  }

  DateTime _dateForIndex(int index) =>
      DateTime.now().add(Duration(days: index));

  String _dateLabel(int index) {
    if (index == 0) return 'Today';
    if (index == 1) return 'Tomorrow';
    return DateFormat('EEE').format(_dateForIndex(index));
  }

  Widget dateSelector() {
    return SizedBox(
      height: 72,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        itemBuilder: (context, index) {
          final selected = selectedDate == index;

          return GestureDetector(
            onTap: () => setState(() => selectedDate = index),
            child: Container(
              width: 66,
              margin: const EdgeInsets.only(right: 9),
              decoration: BoxDecoration(
                color: selected ? AppTheme.primary : AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  _dateLabel(index),
                  style: TextStyle(
                    color: selected ? Colors.black : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget matchTab(String status) {
    final filter = (
      status: status,
      date: DateFormat('yyyy-MM-dd').format(_dateForIndex(selectedDate)),
    );
    final matches = ref.watch(matchesProvider(filter));

    return matches.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ListView(
        padding: const EdgeInsets.only(top: 20),
        children: [
          ApiErrorState(
            error: error,
            onRetry: () => ref.invalidate(matchesProvider(filter)),
          ),
        ],
      ),
      data: (items) => items.isEmpty
          ? ListView(
              padding: const EdgeInsets.only(top: 20),
              children: [
                EmptyState(
                  icon: Icons.sports_soccer,
                  title: _emptyTitle(status),
                  description: 'Belum ada data pertandingan untuk tanggal ini.',
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.only(top: 20, bottom: 20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _matchCard(items[index]),
            ),
    );
  }

  String _emptyTitle(String status) => switch (status) {
    'live' => 'Belum ada pertandingan live',
    'finished' => 'Belum ada hasil pertandingan',
    _ => 'Belum ada jadwal pertandingan',
  };

  Widget _matchCard(FootballMatch match) {
    final localKickoff = match.kickoffAt.toLocal();
    final status = switch (match.status) {
      'live' => 'LIVE',
      'finished' => 'FINISHED',
      _ => 'UPCOMING',
    };

    return MatchCard(
      homeTeam: match.homeClub,
      awayTeam: match.awayClub,
      homeLogo: match.homeLogoUrl ?? '',
      awayLogo: match.awayLogoUrl ?? '',
      time: match.kickoffTimeKnown
          ? DateFormat('dd MMM · HH:mm').format(localKickoff)
          : '${DateFormat('dd MMM').format(localKickoff)} · TBC',
      status: status,
      homeScore: match.homeScore,
      awayScore: match.awayScore,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Matches',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () {
              final filter = (
                status: _statuses[_tabController.index],
                date: DateFormat(
                  'yyyy-MM-dd',
                ).format(_dateForIndex(selectedDate)),
              );
              ref.invalidate(matchesProvider(filter));
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Follow every moment.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 22),
            dateSelector(),
            const SizedBox(height: 22),
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                labelColor: Colors.black,
                unselectedLabelColor: AppTheme.textSecondary,
                labelStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                tabs: const [
                  Tab(text: 'LIVE'),
                  Tab(text: 'UPCOMING'),
                  Tab(text: 'RESULTS'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: _statuses.map(matchTab).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
