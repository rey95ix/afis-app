import 'package:dartz/dartz.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

/// Implementación del repositorio de autenticación
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl({AuthRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? AuthRemoteDataSourceImpl();

  @override
  Future<Either<String, User>> login(String usuario, String password) async {
    try {
      // Obtener token FCM para notificaciones push
      final fcmToken = NotificationService.instance.fcmToken;

      final response = await _remoteDataSource.login(
        usuario,
        password,
        fcmToken: fcmToken,
      );

      if (response.status) {
        // Guardar token y usuario
        await SecureStorageService.saveToken(response.data.token);
        await SecureStorageService.saveUser(response.data.toJson());

        return Right(response.data);
      } else {
        return Left(response.msg);
      }
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, void>> forgotPassword(String email) async {
    try {
      await _remoteDataSource.forgotPassword(email);
      return const Right(null);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, void>> resetPassword(
      String token, String password) async {
    try {
      await _remoteDataSource.resetPassword(token, password);
      return const Right(null);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, User>> refreshToken() async {
    try {
      final user = await _remoteDataSource.refreshToken();

      // Actualizar token y usuario
      await SecureStorageService.saveToken(user.token);
      await SecureStorageService.saveUser(user.toJson());

      return Right(user);
    } catch (e) {
      // Si falla el refresh, hacer logout
      await logout();
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, void>> changePassword(
      String oldPassword, String newPassword) async {
    try {
      await _remoteDataSource.changePassword(oldPassword, newPassword);
      return const Right(null);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<void> logout() async {
    await SecureStorageService.clearAll();
    DioClient.reset();
  }

  @override
  Future<User?> getCurrentUser() async {
    final userData = await SecureStorageService.getUser();
    if (userData != null) {
      return UserModel.fromJson(userData);
    }
    return null;
  }

  @override
  Future<bool> isAuthenticated() async {
    return await SecureStorageService.hasToken();
  }
}
