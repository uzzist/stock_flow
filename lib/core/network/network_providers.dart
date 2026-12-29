import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/session_storage.dart';
import 'api_endpoints.dart';
import 'dio_client.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

Dio _createDio() => Dio(
  BaseOptions(
    baseUrl: ApiEndpoints.baseUrl,
    connectTimeout: ApiEndpoints.connectTimeout,
    receiveTimeout: ApiEndpoints.receiveTimeout,
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ),
);

final sessionExpiredProvider = Provider<StreamController<void>>((ref) {
  final controller = StreamController<void>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

final dioClientProvider = Provider<DioClient>((ref) {
  final sessionExpired = ref.watch(sessionExpiredProvider);
  final dio = _createDio()
    ..interceptors.addAll([
      AuthInterceptor(
        storage: ref.watch(sessionStorageProvider),
        plainDio: _createDio()..interceptors.add(LoggingInterceptor()),
        onSessionExpired: () => sessionExpired.add(null),
      ),
      LoggingInterceptor(),
    ]);
  return DioClient(dio);
});
