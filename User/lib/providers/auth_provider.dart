import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/network/liga_api_client.dart';
import '../model/api/auth_user.dart';
import 'api_providers.dart';

const _accessTokenKey = 'access_token';

final authProvider = ChangeNotifierProvider<AuthProvider>((ref) {
  final provider = AuthProvider(
    api: ref.watch(ligaApiClientProvider),
    storage: const FlutterSecureStorage(),
  );
  provider.restoreSession();
  return provider;
});

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required LigaApiClient api,
    required FlutterSecureStorage storage,
  }) : _api = api,
       _storage = storage;

  final LigaApiClient _api;
  final FlutterSecureStorage _storage;

  AuthUser? _user;
  bool _isLoading = true;
  String? _errorMessage;

  AuthUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get errorMessage => _errorMessage;

  Future<void> restoreSession() async {
    try {
      final token = await _storage.read(key: _accessTokenKey);
      if (token == null || token.isEmpty) return;

      _api.setAccessToken(token);
      _user = await _api.getCurrentUser();
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        _api.setAccessToken(null);
        try {
          await _storage.delete(key: _accessTokenKey);
        } catch (storageError) {
          _errorMessage = 'Sesi tidak valid dan gagal dihapus: $storageError';
        }
      } else {
        _errorMessage = error.message;
      }
    } catch (error) {
      _errorMessage = 'Gagal memulihkan sesi: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) =>
      _authenticate(() => _api.login(email: email.trim(), password: password));

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) => _authenticate(
    () => _api.register(
      name: name.trim(),
      email: email.trim(),
      password: password,
    ),
  );

  Future<bool> _authenticate(
    Future<Map<String, dynamic>> Function() request,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await request();
      final token = response['accessToken'];
      final userData = response['user'];
      if (token is! String || token.isEmpty || userData is! Map) {
        throw const ApiException('Data autentikasi dari server tidak valid.');
      }

      final user = AuthUser.fromJson(Map<String, dynamic>.from(userData));
      await _storage.write(key: _accessTokenKey, value: token);
      _api.setAccessToken(token);
      _user = user;
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Gagal menyimpan sesi: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _storage.delete(key: _accessTokenKey);
      _api.setAccessToken(null);
      _user = null;
      return true;
    } catch (error) {
      _errorMessage = 'Gagal menghapus sesi: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
