import 'package:dio/dio.dart';

import '../config/env_config.dart';

class TmdbException implements Exception {
  final String message;
  final int? statusCode;

  const TmdbException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class TmdbClient {
  final Dio _dio;

  TmdbClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: EnvConfig.baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = EnvConfig.readAccessToken;
          final apiKey = EnvConfig.apiKey;

          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else if (apiKey.isNotEmpty) {
            options.queryParameters['api_key'] = apiKey;
          }
          handler.next(options);
        },
      ),
    );
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final data = e.response?.data;
      String message;
      if (data is Map<String, dynamic> && data['status_message'] is String) {
        message = data['status_message'] as String;
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        message = 'The request timed out. Please try again.';
      } else if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.unknown) {
        message = 'Could not connect to TMDB. Check your internet connection and try again.';
      } else if (statusCode == 401 || statusCode == 403) {
        message = 'TMDB rejected the request. Check that your API credentials are valid.';
      } else if (statusCode == 404) {
        message = 'We could not find what you were looking for.';
      } else if (statusCode == 429) {
        message = 'Too many requests. Please wait a moment and try again.';
      } else if (statusCode != null && statusCode >= 500) {
        message = 'TMDB is having trouble right now. Please try again shortly.';
      } else {
        message = 'Something went wrong while loading data. Please try again.';
      }
      throw TmdbException(message, statusCode: statusCode);
    } catch (e) {
      throw TmdbException('Something went wrong. Please try again.');
    }
  }
}
