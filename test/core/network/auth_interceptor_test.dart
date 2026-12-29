import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/core/network/api_endpoints.dart';
import 'package:stock_flow/core/network/interceptors/auth_interceptor.dart';
import 'package:stock_flow/core/storage/session_storage.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fake_session_storage.dart';

void main() {
  late FakeSessionStorage storage;
  late FakeHttpAdapter adapter;
  late Dio dio;
  late int expirations;
  late Future<FakeResponse> Function() onRefresh;

  setUp(() {
    storage = FakeSessionStorage()
      ..tokens = const AuthTokens(access: 'old', refresh: 'r1');
    expirations = 0;
    onRefresh = () async => (200, {'accessToken': 'new', 'refreshToken': 'r2'});
    adapter = FakeHttpAdapter((options) async {
      if (options.uri.path == ApiEndpoints.refresh) return onRefresh();
      final header = options.headers['Authorization'];
      return header == 'Bearer new'
          ? (200, {'ok': true})
          : (401, {'message': 'expired', 'header': '$header'});
    });
    final base = BaseOptions(baseUrl: ApiEndpoints.baseUrl);
    final plain = Dio(base)..httpClientAdapter = adapter;
    dio = Dio(base)
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AuthInterceptor(
          storage: storage,
          plainDio: plain,
          onSessionExpired: () => expirations++,
        ),
      );
  });

  test('concurrent 401s share one refresh and are retried', () async {
    final responses = await Future.wait([
      dio.get<dynamic>('/a'),
      dio.get<dynamic>('/b'),
      dio.get<dynamic>('/c'),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(
      adapter.requests.where((r) => r.endsWith(ApiEndpoints.refresh)),
      hasLength(1),
    );
    expect(storage.tokens?.access, 'new');
    expect(storage.tokens?.refresh, 'r2');
  });

  test('a rejected refresh ends the session', () async {
    onRefresh = () async => (403, {'message': 'Invalid refresh token'});

    await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));
    expect(expirations, 1);
    expect(storage.tokens, null);
  });

  test('a network failure during refresh keeps the session', () async {
    onRefresh = () async => throw Exception('offline');

    await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));
    expect(expirations, 0);
    expect(storage.tokens?.access, 'old');
  });

  test('signing out during a refresh does not restore tokens', () async {
    onRefresh = () async {
      await storage.clear();
      return (200, {'accessToken': 'new', 'refreshToken': 'r2'});
    };

    await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));
    expect(storage.tokens, null);
  });

  test('tokens are not sent to login or other hosts', () async {
    for (final url in [ApiEndpoints.login, 'https://example.com/a']) {
      await expectLater(
        dio.get<dynamic>(url),
        throwsA(
          isA<DioException>().having(
            (e) => (e.response?.data as Map)['header'],
            'header',
            'null',
          ),
        ),
      );
    }
    expect(adapter.requests, hasLength(2));
  });
}
