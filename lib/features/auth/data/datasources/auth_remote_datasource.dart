import 'package:dio/dio.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/network/dio_client.dart';
import '../models/login_response_model.dart';
import '../models/user_model.dart';

/// Datasource remoto para autenticación
abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login(String usuario, String password, {String? fcmToken});
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(String token, String password);
  Future<UserModel> refreshToken();
  Future<void> changePassword(String oldPassword, String newPassword);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio = DioClient.instance;

  @override
  Future<LoginResponseModel> login(String usuario, String password, {String? fcmToken}) async {
    try {
      final data = <String, dynamic>{
        'usuario': usuario,
        'password': password,
      };

      // Solo enviar fcm_token si viene y no está vacío
      if (fcmToken != null && fcmToken.isNotEmpty) {
        data['fcm_token'] = fcmToken;
      }

      final response = await _dio.post(
        ApiConfig.login,
        data: data,
      );

      return LoginResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post(
        ApiConfig.forgotPassword,
        data: {'email': email},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> resetPassword(String token, String password) async {
    try {
      await _dio.post(
        ApiConfig.resetPassword,
        data: {
          'token': token,
          'password': password,
        },
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserModel> refreshToken() async {
    try {
      final response = await _dio.post(ApiConfig.refreshToken);
      final data = response.data['data'] as Map<String, dynamic>;
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> changePassword(String oldPassword, String newPassword) async {
    try {
      await _dio.patch(
        ApiConfig.changePassword,
        data: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        },
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final message = data['message'] ?? data['msg'] ?? 'Error desconocido';
        return Exception(message);
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Tiempo de conexión agotado');
      case DioExceptionType.connectionError:
        return Exception('Error de conexión. Verifica tu internet.');
      default:
        return Exception('Error de red: ${e.message}');
    }
  }
}
