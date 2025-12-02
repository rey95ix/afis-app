/// Configuración de la API del backend
class ApiConfig {
  ApiConfig._();

  /// URL base del backend
  /// TODO: Cambiar a la URL de producción cuando se despliegue
  static const String baseUrl = 'https://afis-bk.edal.group';

  /// Timeout para las peticiones (en milisegundos)
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  /// Endpoints de autenticación
  static const String login = '/auth/sign-in';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String refreshToken = '/auth/sign-in-with-token';
  static const String changePassword = '/auth/change-password';
}
