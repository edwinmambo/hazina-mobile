import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/core/storage/secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'dio_client.g.dart';

const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

String resolveApiBaseUrl([String? customOverride]) {
  if (customOverride != null && customOverride.trim().isNotEmpty) {
    return customOverride.trim();
  }
  if (_envApiBaseUrl.isNotEmpty) {
    return _envApiBaseUrl;
  }
  if (kIsWeb) {
    return 'http://localhost:3000/api/v1';
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000/api/v1';
  }
  return 'http://localhost:3000/api/v1';
}

abstract final class TokenStorageKeys {
  static const accessToken = 'hazina_access_token';
  static const refreshToken = 'hazina_refresh_token';
  static const customApiUrl = 'hazina_custom_api_url';
}

@Riverpod(keepAlive: true)
Dio dioClient(Ref ref) {
  final secure = ref.watch(secureStorageProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final baseUrl = resolveApiBaseUrl(prefs.getString(TokenStorageKeys.customApiUrl));

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(_AuthRefreshInterceptor(dio: dio, storage: secure, prefs: prefs));
  return dio;
}

class _AuthRefreshInterceptor extends QueuedInterceptorsWrapper {
  new({required this.dio, required this.storage, required this.prefs});

  final Dio dio;
  final FlutterSecureStorage storage;
  final SharedPreferencesWithCache prefs;

  String get _effectiveBaseUrl => resolveApiBaseUrl(prefs.getString(TokenStorageKeys.customApiUrl));

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.baseUrl = _effectiveBaseUrl;
    final hasHeader = options.headers.containsKey('Authorization');
    if (!hasHeader) {
      final token = await storage.read(key: TokenStorageKeys.accessToken);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final path = err.requestOptions.path;
    final alreadyRetried = err.requestOptions.extra['retried_after_refresh'] == true;

    if (status == 401 && !alreadyRetried && !path.contains('/auth/')) {
      final refreshToken = await storage.read(key: TokenStorageKeys.refreshToken);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          final refreshDio = Dio(
            BaseOptions(
              baseUrl: _effectiveBaseUrl,
              headers: const {'Content-Type': 'application/json'},
            ),
          );
          final res = await refreshDio.post<Map<String, dynamic>>(
            '/auth/refresh',
            data: {'refreshToken': refreshToken},
          );
          final body = res.data;
          final newAccess = body?['accessToken'] as String?;
          final newRefresh = body?['refreshToken'] as String?;

          if (newAccess != null && newRefresh != null) {
            await storage.write(key: TokenStorageKeys.accessToken, value: newAccess);
            await storage.write(key: TokenStorageKeys.refreshToken, value: newRefresh);

            final retryOptions = err.requestOptions;
            retryOptions.extra['retried_after_refresh'] = true;
            retryOptions.headers['Authorization'] = 'Bearer $newAccess';
            final retryResponse = await dio.fetch<dynamic>(retryOptions);
            return handler.resolve(retryResponse);
          }
        } on Object {
          await storage.delete(key: TokenStorageKeys.accessToken);
          await storage.delete(key: TokenStorageKeys.refreshToken);
        }
      }
    }
    handler.next(err);
  }
}
