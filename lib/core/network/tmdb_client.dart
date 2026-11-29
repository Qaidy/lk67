import 'package:dio/dio.dart';

import '../config/env_config.dart';

class TmdbException implements Exception {
  final String message;
  final int? statusCode;

  const TmdbException(this.message, {this.statusCode});

  @override
  String toString() => 'TmdbException($statusCode): $message';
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
      String message = 'Network error occurred';
      if (data is Map<String, dynamic> && data['status_message'] is String) {
        message = data['status_message'] as String;
      } else if (e.message != null && e.message!.isNotEmpty) {
        message = e.message!;
      }
      throw TmdbException(message, statusCode: statusCode);
    } catch (e) {
      throw TmdbException(e.toString());
    }
  }
}
