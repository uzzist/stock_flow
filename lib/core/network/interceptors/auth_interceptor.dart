import 'package:dio/dio.dart';

import '../../storage/session_storage.dart';
import '../api_endpoints.dart';

class AuthInterceptor extends Interceptor {
  static const _retriedKey = 'auth_retried';
  static const _publicPaths = {ApiEndpoints.login, ApiEndpoints.refresh};

  final SessionStorage _storage;
  final Dio _plainDio;
  final void Function() _onSessionExpired;
  Future<String?>? _refreshing;

  AuthInterceptor({
    required this._storage,
    required this._plainDio,
    required this._onSessionExpired,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_needsToken(options)) {
      try {
        final tokens = await _storage.readTokens();
        if (tokens != null) _setToken(options, tokens.access);
      } catch (error) {
        handler.reject(DioException(requestOptions: options, error: error));
        return;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        !_needsToken(options) ||
        options.extra[_retriedKey] == true) {
      handler.next(err);
      return;
    }

    try {
      final token = await _freshToken(options.headers['Authorization']);
      if (token == null) {
        handler.next(err);
        return;
      }
      options.extra[_retriedKey] = true;
      _setToken(options, token);
      handler.resolve(await _plainDio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(err);
    }
  }

  bool _needsToken(RequestOptions options) =>
      options.uri.host == Uri.parse(ApiEndpoints.baseUrl).host &&
      !_publicPaths.contains(options.uri.path);

  void _setToken(RequestOptions options, String token) =>
      options.headers['Authorization'] = 'Bearer $token';

  // Requests that fail together share one refresh, and a request that used an
  // older token picks up the one already refreshed.
  Future<String?> _freshToken(Object? usedHeader) async {
    final tokens = await _storage.readTokens();
    if (tokens == null) return null;
    if (usedHeader != 'Bearer ${tokens.access}') return tokens.access;
    return _refreshing ??= _refresh(tokens)
        .whenComplete(() => _refreshing = null);
  }

  Future<String?> _refresh(AuthTokens tokens) async {
    try {
      final response = await _plainDio.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: {
          'refreshToken': tokens.refresh,
          'expiresInMins': ApiEndpoints.accessTokenMinutes,
        },
      );
      final fresh = AuthTokens(
        access: response.data!['accessToken'] as String,
        refresh: response.data!['refreshToken'] as String,
      );
      // The user may have signed out while the refresh was running.
      final current = await _storage.readTokens();
      if (current?.refresh != tokens.refresh) return null;
      await _storage.saveTokens(fresh);
      return fresh.access;
    } on DioException catch (error) {
      if (const {400, 401, 403}.contains(error.response?.statusCode)) {
        await _storage.clear();
        _onSessionExpired();
      }
      return null;
    }
  }
}
