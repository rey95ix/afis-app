import 'package:dartz/dartz.dart';
import '../entities/user.dart';

/// Interfaz del repositorio de autenticación
abstract class AuthRepository {
  Future<Either<String, User>> login(String usuario, String password);
  Future<Either<String, void>> forgotPassword(String email);
  Future<Either<String, void>> resetPassword(String token, String password);
  Future<Either<String, User>> refreshToken();
  Future<Either<String, void>> changePassword(String oldPassword, String newPassword);
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<bool> isAuthenticated();
}
