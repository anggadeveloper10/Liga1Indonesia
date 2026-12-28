import 'package:go_router/go_router.dart';

import '../../screens/home/home_screen.dart';
import '../../screens/matches/matches_screen.dart';
import '../../screens/matches/match_detail_screen.dart';
import '../../screens/standings/standings_screen.dart';
import '../../screens/clubs/clubs_screen.dart';
import '../../screens/players/players_screen.dart';
import '../../screens/news/news_screen.dart';
import '../../screens/news/news_detail_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/auth/auth_screen.dart';
import '../../screens/fantasy/fantasy_screen.dart';
import '../../screens/fantasy/fantasy_team_screen.dart';
import '../../screens/fantasy/fantasy_pick_team_screen.dart';
import '../../screens/fantasy/fantasy_player_market_screen.dart';
import '../../screens/fantasy/fantasy_player_detail_screen.dart';
import '../../screens/fantasy/fantasy_transfers_screen.dart';
import '../../screens/fantasy/fantasy_points_screen.dart';
import '../../screens/fantasy/fantasy_leagues_screen.dart';
import '../../screens/fantasy/fantasy_league_detail_screen.dart';
import '../../widgets/main_navigation.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/home',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return MainNavigation(location: state.uri.path, child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/matches',
            builder: (context, state) => const MatchesScreen(),
          ),
          GoRoute(
            path: '/standings',
            builder: (context, state) => const StandingsScreen(),
          ),
          GoRoute(
            path: '/clubs',
            builder: (context, state) => ClubsScreen(
              favoritesOnly: state.uri.queryParameters['favorites'] == 'true',
            ),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/fantasy',
            builder: (context, state) => const FantasyScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const AuthScreen(isRegister: false),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const AuthScreen(isRegister: true),
      ),
      GoRoute(
        path: '/players',
        builder: (context, state) => const PlayersScreen(),
      ),
      GoRoute(path: '/news', builder: (context, state) => const NewsScreen()),
      GoRoute(
        path: '/news/:id',
        builder: (context, state) =>
            NewsDetailScreen(articleId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/fantasy/team',
        builder: (context, state) => const FantasyTeamScreen(),
      ),
      GoRoute(
        path: '/fantasy/pick-team',
        builder: (context, state) => const FantasyPickTeamScreen(),
      ),
      GoRoute(
        path: '/fantasy/market',
        builder: (context, state) => const FantasyPlayerMarketScreen(),
      ),
      GoRoute(
        path: '/fantasy/player/:id',
        builder: (context, state) =>
            FantasyPlayerDetailScreen(playerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/fantasy/transfers',
        builder: (context, state) => const FantasyTransfersScreen(),
      ),
      GoRoute(
        path: '/fantasy/points',
        builder: (context, state) => const FantasyPointsScreen(),
      ),
      GoRoute(
        path: '/fantasy/leagues',
        builder: (context, state) => const FantasyLeaguesScreen(),
      ),
      GoRoute(
        path: '/fantasy/leagues/:id',
        builder: (context, state) =>
            FantasyLeagueDetailScreen(leagueId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/match/:id',
        builder: (context, state) =>
            MatchDetailScreen(matchId: state.pathParameters['id']!),
      ),
    ],
  );
}
