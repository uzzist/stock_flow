import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException({required this.message, this.statusCode});

  factory ApiException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message:
              'Connection timed out. Please check your network connection.',
        );
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String serverMessage = 'Server error occurred.';

        if (data is Map<String, dynamic> && data.containsKey('message')) {
          serverMessage = data['message'].toString();
        }

        switch (statusCode) {
          case 400:
            return ApiException(message: serverMessage, statusCode: 400);
          case 401:
            return ApiException(
              message: 'Unauthorized. Please log in again.',
              statusCode: 401,
            );
          case 403:
            return ApiException(message: 'Access denied.', statusCode: 403);
          case 404:
            return ApiException(
              message: 'Requested resource not found.',
              statusCode: 404,
            );
          case 500:
          default:
            return ApiException(
              message: 'Internal server error ($statusCode).',
              statusCode: statusCode,
            );
        }
      case DioExceptionType.cancel:
        return const ApiException(message: 'Request was cancelled.');
      case DioExceptionType.connectionError:
        return const ApiException(message: 'No internet connection detected.');
      default:
        return const ApiException(
          message: 'An unexpected network error occurred.',
        );
    }
  }

  @override
  String toString() => message;
}
