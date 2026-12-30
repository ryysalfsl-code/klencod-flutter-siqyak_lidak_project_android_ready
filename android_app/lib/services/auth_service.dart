import 'package:dio/dio.dart';
import 'api_client.dart';
import 'session_store.dart';

class AuthService {
  Future<void> login({required String phone, required String password}) async {
    try {
      final response = await ApiClient.instance.post('/api/v1/auth/login', data: {
        'phone': phone.trim(),
        'password': password,
      });
      final data = response.data as Map<String, dynamic>;
      await SessionStore.save(data['access_token'] as String);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('رقم الهاتف أو كلمة المرور غير صحيحة');
      }
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('تعذر الاتصال بالخادم. تحقق من الإنترنت وعنوان الخادم.');
      }
      final body = e.response?.data;
      if (body is Map && body['detail'] != null) {
        throw Exception(body['detail'].toString());
      }
      throw Exception('تعذر تسجيل الدخول. حاول مرة أخرى.');
    }
  }
}
