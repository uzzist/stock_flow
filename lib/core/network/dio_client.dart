import 'package:dio/dio.dart';

import 'api_exception.dart';

class DioClient {
  final Dio _dio;

  DioClient(this._dio);

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _send(
    () => _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      options: options,
    ),
  );

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _send(
    () => _dio.post<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    ),
  );

  Future<dynamic> put(String path, {dynamic data, Options? options}) =>
      _send(() => _dio.put<dynamic>(path, data: data, options: options));

  Future<dynamic> delete(String path, {Options? options}) =>
      _send(() => _dio.delete<dynamic>(path, options: options));

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      return (await request()).data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
