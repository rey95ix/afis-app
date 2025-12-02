import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/change_password_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../home_screen.dart';

/// Provider del router
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _AuthNotifierListenable(ref),
    redirect: (context, state) {
      final status = authState.status;
      final isAuthenticated = status == AuthStatus.authenticated;
      final isLoading = status == AuthStatus.loading || status == AuthStatus.initial;
      final isSplash = state.matchedLocation == '/splash';
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/forgot-password' ||
          state.matchedLocation.startsWith('/reset-password');

      // Si esta cargando, ir o quedarse en splash
      if (isLoading) {
        return isSplash ? null : '/splash';
      }

      // Si termino de cargar y esta en splash, redirigir segun estado
      if (isSplash) {
        return isAuthenticated ? '/home' : '/login';
      }

      // Si no esta autenticado y no esta en ruta de auth, ir a login
      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      // Si esta autenticado y esta en ruta de auth, ir a home
      if (isAuthenticated && isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      // Splash screen
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),

      // Rutas de autenticacion
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password/:token',
        name: 'resetPassword',
        builder: (context, state) {
          final token = state.pathParameters['token'] ?? '';
          return ResetPasswordPage(token: token);
        },
      ),

      // Rutas protegidas
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/change-password',
        name: 'changePassword',
        builder: (context, state) => const ChangePasswordPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Pagina no encontrada: ${state.matchedLocation}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/login'),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );
});

/// Clase para notificar cambios de autenticacion al router
class _AuthNotifierListenable extends ChangeNotifier {
  final Ref _ref;
  AuthStatus? _lastStatus;

  _AuthNotifierListenable(this._ref) {
    _ref.listen<AuthState>(authProvider, (previous, next) {
      if (_lastStatus != next.status) {
        _lastStatus = next.status;
        notifyListeners();
      }
    });
  }
}
