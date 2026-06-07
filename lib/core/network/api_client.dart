import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppConfig {
  static String baseUrl = 'http://localhost:3000';
}

bool _isRefreshing = false;
final List<Completer<String?>> _refreshQueue = [];

final Dio dio = _createDio();

Dio _createDio() {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 3),
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      options.baseUrl = AppConfig.baseUrl;
      const storage = FlutterSecureStorage();
      final accessToken = await storage.read(key: 'access_token');
      if (accessToken != null) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
      return handler.next(options);
    },
    onError: (DioException e, handler) async {
      if (e.response?.statusCode == 401) {
        const storage = FlutterSecureStorage();
        final refreshToken = await storage.read(key: 'refresh_token');

        if (refreshToken == null) {
          return handler.next(e);
        }

        if (_isRefreshing) {
          final completer = Completer<String?>();
          _refreshQueue.add(completer);
          final newToken = await completer.future;
          if (newToken != null) {
            e.requestOptions.headers['Authorization'] = 'Bearer $newToken';
            try {
              final response = await dio.fetch(e.requestOptions);
              return handler.resolve(response);
            } catch (retryError) {
              if (retryError is DioException) {
                return handler.next(retryError);
              }
              return handler.next(e);
            }
          } else {
            return handler.next(e);
          }
        }

        _isRefreshing = true;

        try {
          final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.baseUrl));
          final response = await refreshDio.post('/api/auth/account/refresh_token', data: {
            'refresh_token': refreshToken,
          });

          if (response.statusCode == 200 || response.statusCode == 201) {
            final data = response.data as Map<String, dynamic>;
            final newAccessToken = data['access_token'] as String;
            final newRefreshToken = data['refresh_token'] as String;

            await storage.write(key: 'access_token', value: newAccessToken);
            await storage.write(key: 'refresh_token', value: newRefreshToken);

            for (var completer in _refreshQueue) {
              completer.complete(newAccessToken);
            }
            _refreshQueue.clear();

            e.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
            final retryResponse = await dio.fetch(e.requestOptions);
            return handler.resolve(retryResponse);
          }
        } catch (refreshError) {
          for (var completer in _refreshQueue) {
            completer.complete(null);
          }
          _refreshQueue.clear();
          return handler.next(e);
        } finally {
          _isRefreshing = false;
        }
      }
      return handler.next(e);
    },
  ));

  return dio;
}
