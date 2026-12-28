import 'package:dio/dio.dart';

import '../../model/api/club.dart';
import '../../model/api/competition.dart';
import '../../model/api/football_match.dart';
import '../../model/api/news_article.dart';
import '../../model/api/standing.dart';
import '../../model/api/auth_user.dart';
import '../../model/fantasy/fantasy_player.dart';
import '../../model/fantasy/fantasy_team.dart';

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.1.9:3000/api/v1',
);

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class LigaApiClient {
  LigaApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              headers: const {'Accept': 'application/json'},
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  String? _accessToken;

  void setAccessToken(String? token) {
    _accessToken = token;
  }

  Future<Map<String, dynamic>> _postData(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: body);
      final responseBody = response.data;
      if (responseBody is! Map || responseBody['data'] is! Map) {
        throw const ApiException('Format respons server tidak sesuai.');
      }
      return Map<String, dynamic>.from(responseBody['data'] as Map);
    } on DioException catch (error) {
      throw _parseDioException(error);
    }
  }

  ApiException _parseDioException(DioException error) {
    final responseBody = error.response?.data;
    if (responseBody is Map && responseBody['error'] is Map) {
      final message = (responseBody['error'] as Map)['message'];
      if (message is String && message.isNotEmpty) {
        return ApiException(message, statusCode: error.response?.statusCode);
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const ApiException(
        'Tidak dapat terhubung ke server. Pastikan backend berjalan di '
        '192.168.1.9:3000 dan perangkat berada di jaringan yang sama.',
      );
    }

    return ApiException(
      'Permintaan ke server gagal'
      '${error.response?.statusCode == null ? '.' : ' (${error.response!.statusCode}).'}',
      statusCode: error.response?.statusCode,
    );
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) => _postData(
    '/auth/login',
    body: {'email': email, 'password': password},
  );

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) => _postData(
    '/auth/register',
    body: {'name': name, 'email': email, 'password': password},
  );

  Future<AuthUser> getCurrentUser() async {
    try {
      final response = await _dio.get<dynamic>('/auth/me');
      final body = response.data;
      if (body is! Map || body['data'] is! Map) {
        throw const ApiException('Format respons server tidak sesuai.');
      }
      return AuthUser.fromJson(Map<String, dynamic>.from(body['data'] as Map));
    } on DioException catch (error) {
      throw _parseDioException(error);
    }
  }

  Future<NewsArticle> getNewsArticle(String id) async {
    try {
      final response = await _dio.get<dynamic>('/news/$id');
      final body = response.data;
      if (body is! Map || body['data'] is! Map) {
        throw const ApiException('Format respons server tidak sesuai.');
      }
      return NewsArticle.fromJson(
        Map<String, dynamic>.from(body['data'] as Map),
      );
    } on DioException catch (error) {
      throw _parseDioException(error);
    }
  }

  Future<FantasyTeam> getFantasyTeam() async {
    try {
      final response = await _dio.get<dynamic>('/fantasy/team');
      final body = response.data;
      if (body is! Map || body['data'] is! Map) {
        throw const ApiException('Format respons server tidak sesuai.');
      }
      return FantasyTeam.fromJson(
        Map<String, dynamic>.from(body['data'] as Map),
      );
    } on DioException catch (error) {
      throw _parseDioException(error);
    }
  }

  Future<FantasyTeam> updateFantasyTeam(FantasyTeam team) async {
    try {
      final response = await _dio.put<dynamic>(
        '/fantasy/team',
        data: {
          'name': team.name,
          'formation': team.formation,
          'playerIds': team.playerIds,
        },
      );
      final body = response.data;
      if (body is! Map || body['data'] is! Map) {
        throw const ApiException('Format respons server tidak sesuai.');
      }
      return FantasyTeam.fromJson(
        Map<String, dynamic>.from(body['data'] as Map),
      );
    } on DioException catch (error) {
      throw _parseDioException(error);
    }
  }

  Future<List<Map<String, dynamic>>> _getList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      final body = response.data;
      if (body is! Map || body['data'] is! List) {
        throw const ApiException('Format respons server tidak sesuai.');
      }

      return (body['data'] as List).map((item) {
        if (item is! Map) {
          throw const ApiException('Format data dari server tidak sesuai.');
        }
        return Map<String, dynamic>.from(item);
      }).toList();
    } on DioException catch (error) {
      throw _parseDioException(error);
    }
  }

  Future<List<Competition>> getCompetitions() async {
    final rows = await _getList('/competitions');
    return rows.map(Competition.fromJson).toList();
  }

  Future<List<Club>> getClubs({String? competitionId, String? search}) async {
    final rows = await _getList(
      '/clubs',
      queryParameters: {
        'limit': 100,
        if (competitionId != null) 'competitionId': competitionId,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return rows.map(Club.fromJson).toList();
  }

  Future<List<FantasyPlayer>> getPlayers({
    String? clubId,
    String? position,
    String? search,
  }) async {
    final rows = await _getList(
      '/players',
      queryParameters: {
        'limit': 100,
        if (clubId != null) 'clubId': clubId,
        if (position != null) 'position': position,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return rows.map(FantasyPlayer.fromJson).toList();
  }

  Future<List<FootballMatch>> getMatches({
    required String status,
    required String date,
  }) async {
    final rows = await _getList(
      '/matches',
      queryParameters: {'status': status, 'date': date, 'limit': 100},
    );
    return rows.map(FootballMatch.fromJson).toList();
  }

  Future<List<Standing>> getStandings({String? competitionId}) async {
    final rows = await _getList(
      '/standings',
      queryParameters: {
        if (competitionId != null) 'competitionId': competitionId,
      },
    );
    return rows.map(Standing.fromJson).toList();
  }

  Future<List<NewsArticle>> getNews({
    String? category,
    String? search,
  }) async {
    final rows = await _getList(
      '/news',
      queryParameters: {
        'limit': 100,
        if (category != null) 'category': category,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return rows.map(NewsArticle.fromJson).toList();
  }
}
