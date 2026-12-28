import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../model/api/football_match.dart';
import '../../model/api/news_article.dart';
import '../../model/api/standing.dart';
import '../../providers/api_providers.dart';
import '../../widgets/api_error_state.dart';
import '../../widgets/match_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(),
                  const SizedBox(height: 28),
                  _buildWelcome(),
                  const SizedBox(height: 24),
                  _buildCompetitionBanner(),
                  const SizedBox(height: 28),
                  _buildSectionTitle('Explore', 'Jelajahi Liga Indonesia'),
                  const SizedBox(height: 16),
                  _buildQuickMenu(context),
                  const SizedBox(height: 28),
                  _buildMatchSection(context, ref),
                  const SizedBox(height: 28),
                  _buildStandingsSection(context, ref),
                  const SizedBox(height: 28),
                  _buildNewsSection(context, ref),
                  const SizedBox(height: 20),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.sports_soccer, color: Colors.black, size: 28),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'LIGA INDONESIA',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              'FOOTBALL CENTER',
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.textSecondary,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.person_outline, color: Colors.white),
        ),
      ],
    );
  }

  // WELCOME

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat datang,',
          style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 4),
        const Text(
          'Football Fans! ⚽',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Ikuti perkembangan sepak bola Indonesia.',
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  // COMPETITION BANNER

  Widget _buildCompetitionBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF087F56), Color(0xFF064D3B), Color(0xFF102A25)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -25,
            child: Icon(
              Icons.sports_soccer,
              size: 130,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'INDONESIAN FOOTBALL',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Satu Lapangan.\nRibuan Cerita.',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Semua informasi sepak bola Indonesia\nada dalam satu aplikasi.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'EXPLORE COMPETITIONS',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SECTION TITLE

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  // QUICK MENU

  Widget _buildQuickMenu(BuildContext context) {
    final menus = [
      {'title': 'Matches', 'icon': Icons.sports_soccer, 'route': '/matches'},
      {'title': 'Standings', 'icon': Icons.leaderboard, 'route': '/standings'},
      {'title': 'Clubs', 'icon': Icons.shield, 'route': '/clubs'},
      {'title': 'Players', 'icon': Icons.groups, 'route': '/players'},
      {'title': 'News', 'icon': Icons.newspaper, 'route': '/news'},
    ];

    return SizedBox(
      height: 95,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: menus.length,
        itemBuilder: (context, index) {
          final menu = menus[index];

          return GestureDetector(
            onTap: () {
              context.go(menu['route'] as String);
            },
            child: SizedBox(
              width: 75,
              child: Column(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Icon(
                      menu['icon'] as IconData,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    menu['title'] as String,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // MATCH SECTION

  Widget _buildMatchSection(BuildContext context, WidgetRef ref) {
    final filter = (
      status: 'scheduled',
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final matches = ref.watch(matchesProvider(filter));

    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pertandingan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () => context.go('/matches'),
              child: const Text(
                'Lihat semua',
                style: TextStyle(color: AppTheme.primary, fontSize: 11),
              ),
            ),
          ],
        ),
        matches.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => ApiErrorState(
            error: error,
            onRetry: () => ref.invalidate(matchesProvider(filter)),
          ),
          data: (items) => items.isEmpty
              ? _buildEmptyState(
                  icon: Icons.sports_soccer,
                  title: 'Belum ada jadwal hari ini',
                  description: 'Jadwal pertandingan akan muncul di sini.',
                )
              : Column(
                  children: items.take(2).map(_buildMatchPreview).toList(),
                ),
        ),
      ],
    );
  }

  // STANDINGS SECTION

  Widget _buildStandingsSection(BuildContext context, WidgetRef ref) {
    final competitions = ref.watch(competitionsProvider);
    final competitionList = competitions.valueOrNull ?? const [];
    final competitionId = competitionList.isEmpty
        ? null
        : competitionList.first.id;
    final standings = ref.watch(standingsProvider(competitionId));

    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Klasemen',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () => context.go('/standings'),
              child: const Text(
                'Lihat semua',
                style: TextStyle(color: AppTheme.primary, fontSize: 11),
              ),
            ),
          ],
        ),
        standings.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => ApiErrorState(
            error: error,
            onRetry: () => ref.invalidate(standingsProvider(competitionId)),
          ),
          data: (items) => items.isEmpty
              ? _buildEmptyState(
                  icon: Icons.leaderboard,
                  title: 'Klasemen belum tersedia',
                  description: 'Klasemen akan muncul setelah data tersedia.',
                )
              : Column(
                  children: items
                      .take(5)
                      .toList()
                      .asMap()
                      .entries
                      .map(
                        (entry) =>
                            _buildStandingPreview(entry.key + 1, entry.value),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildMatchPreview(FootballMatch match) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MatchCard(
        homeTeam: match.homeClub,
        awayTeam: match.awayClub,
        homeLogo: match.homeLogoUrl ?? '',
        awayLogo: match.awayLogoUrl ?? '',
        time: DateFormat('HH:mm').format(match.kickoffAt.toLocal()),
        status: match.status == 'live' ? 'LIVE' : 'UPCOMING',
        homeScore: match.homeScore,
        awayScore: match.awayScore,
      ),
    );
  }

  Widget _buildStandingPreview(int rank, Standing standing) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              style: const TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              standing.clubName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            '${standing.points} PTS',
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // NEWS SECTION

  Widget _buildNewsSection(BuildContext context, WidgetRef ref) {
    final filter = (category: null, search: null);
    final news = ref.watch(newsProvider(filter));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          'Latest News',
          'Berita terbaru sepak bola Indonesia',
        ),
        const SizedBox(height: 15),
        news.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => ApiErrorState(
            error: error,
            onRetry: () => ref.invalidate(newsProvider(filter)),
          ),
          data: (items) => items.isEmpty
              ? _buildEmptyState(
                  icon: Icons.newspaper,
                  title: 'Belum ada berita',
                  description: 'Berita terbaru akan muncul di sini.',
                )
              : Column(
                  children: items
                      .take(3)
                      .map((article) => _buildNewsPreview(context, article))
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildNewsPreview(BuildContext context, NewsArticle article) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => context.push('/news/${article.id}'),
        leading: const CircleAvatar(
          backgroundColor: AppTheme.surfaceLight,
          child: Icon(Icons.newspaper_outlined, color: AppTheme.primary),
        ),
        title: Text(
          article.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            article.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
          ),
        ),
      ),
    );
  }

  // EMPTY STATE

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 35, color: AppTheme.textSecondary),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              height: 1.5,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
