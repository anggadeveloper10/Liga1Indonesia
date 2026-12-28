import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/liga_api_client.dart';
import '../model/api/club.dart';
import '../model/api/competition.dart';
import '../model/api/football_match.dart';
import '../model/api/news_article.dart';
import '../model/api/standing.dart';
import '../model/fantasy/fantasy_player.dart';

final ligaApiClientProvider = Provider<LigaApiClient>((ref) => LigaApiClient());

final competitionsProvider = FutureProvider<List<Competition>>(
  (ref) => ref.watch(ligaApiClientProvider).getCompetitions(),
);

typedef ClubsFilter = ({String? competitionId, String? search});

final clubsProvider = FutureProvider.family<List<Club>, ClubsFilter>(
  (ref, filter) => ref
      .watch(ligaApiClientProvider)
      .getClubs(competitionId: filter.competitionId, search: filter.search),
);

typedef PlayersFilter = ({String? position, String? search});

final playersProvider =
    FutureProvider.family<List<FantasyPlayer>, PlayersFilter>(
      (ref, filter) => ref
          .watch(ligaApiClientProvider)
          .getPlayers(position: filter.position, search: filter.search),
    );

final fantasyCatalogProvider = FutureProvider<List<FantasyPlayer>>(
  (ref) => ref.watch(ligaApiClientProvider).getPlayers(),
);

typedef MatchesFilter = ({String status, String date});

final matchesProvider =
    FutureProvider.family<List<FootballMatch>, MatchesFilter>(
      (ref, filter) => ref
          .watch(ligaApiClientProvider)
          .getMatches(status: filter.status, date: filter.date),
    );

final standingsProvider = FutureProvider.family<List<Standing>, String?>(
  (ref, competitionId) => ref
      .watch(ligaApiClientProvider)
      .getStandings(competitionId: competitionId),
);

typedef NewsFilter = ({String? category, String? search});

final newsProvider = FutureProvider.family<List<NewsArticle>, NewsFilter>(
  (ref, filter) => ref.watch(ligaApiClientProvider).getNews(
    category: filter.category,
    search: filter.search,
  ),
);

final newsArticleProvider = FutureProvider.family<NewsArticle, String>(
  (ref, id) => ref.watch(ligaApiClientProvider).getNewsArticle(id),
);
