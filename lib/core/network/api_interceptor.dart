import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';

/// Interceptor para agregar JWT token a todas las peticiones
class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorageService.getToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token inválido o expirado - limpiar storage
      SecureStorageService.clearAll();
    }
    return handler.next(err);
  }
}
