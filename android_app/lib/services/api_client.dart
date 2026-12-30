import 'package:dio/dio.dart';
import 'app_config.dart';
import 'session_store.dart';

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();
  Dio? _dio;

  Future<Dio> get client async {
    final baseUrl = await AppConfig.getBaseUrl();
    _dio ??= Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    ));
    _dio!.options.baseUrl = baseUrl;
    final token = await SessionStore.readToken();
    if (token == null || token.isEmpty) {
      _dio!.options.headers.remove('Authorization');
    } else {
      _dio!.options.headers['Authorization'] = 'Bearer $token';
    }
    return _dio!;
  }

  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query}) async =>
      (await client).get(path, queryParameters: query);

  Future<Response<dynamic>> post(String path, {Object? data}) async =>
      (await client).post(path, data: data);
}
