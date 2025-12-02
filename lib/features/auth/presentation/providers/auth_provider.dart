import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Provider del repositorio de autenticación
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

/// Estado de autenticación
enum AuthStatus { initial, authenticated, unauthenticated, loading }

/// Estado del módulo de autenticación
class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.isLoading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Notifier para el estado de autenticación
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState());

  /// Verificar estado de autenticación al iniciar
  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);

    final isAuth = await _repository.isAuthenticated();

    if (isAuth) {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        // Intentar refrescar el token
        final result = await _repository.refreshToken();
        result.fold(
          (error) {
            state = state.copyWith(
              status: AuthStatus.unauthenticated,
              user: null,
            );
          },
          (refreshedUser) {
            state = state.copyWith(
              status: AuthStatus.authenticated,
              user: refreshedUser,
            );
          },
        );
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  /// Iniciar sesión
  Future<bool> login(String usuario, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.login(usuario, password);

    return result.fold(
      (error) {
        state = state.copyWith(
          isLoading: false,
          error: error,
        );
        return false;
      },
      (user) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isLoading: false,
          error: null,
        );
        return true;
      },
    );
  }

  /// Cerrar sesión
  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Solicitar recuperación de contraseña
  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.forgotPassword(email);

    return result.fold(
      (error) {
        state = state.copyWith(isLoading: false, error: error);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false, error: null);
        return true;
      },
    );
  }

  /// Restablecer contraseña
  Future<bool> resetPassword(String token, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.resetPassword(token, password);

    return result.fold(
      (error) {
        state = state.copyWith(isLoading: false, error: error);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false, error: null);
        return true;
      },
    );
  }

  /// Cambiar contraseña
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.changePassword(oldPassword, newPassword);

    return result.fold(
      (error) {
        state = state.copyWith(isLoading: false, error: error);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false, error: null);
        return true;
      },
    );
  }

  /// Limpiar error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider principal de autenticación
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});

/// Provider para el usuario actual
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

/// Provider para verificar si está autenticado
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).status == AuthStatus.authenticated;
});
