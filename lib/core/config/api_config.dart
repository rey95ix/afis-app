/// Configuracion de la API del backend
class ApiConfig {
  ApiConfig._();

  /// URL base del backend
  /// TODO: Cambiar a la URL de produccion cuando se despliegue
  static const String baseUrl = 'https://afis-bk.edal.group';

  /// Timeout para las peticiones (en milisegundos)
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  /// Endpoints de autenticacion
  static const String login = '/auth/sign-in';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String refreshToken = '/auth/sign-in-with-token';
  static const String changePassword = '/auth/change-password';

  /// Endpoints de Salidas Temporales OT
  static const String salidasTemporalesOt = '/inventario/salidas-temporales-ot';
  static String salidaTemporalOtById(int id) =>
      '/inventario/salidas-temporales-ot/$id';
  static String cancelarSalidaTemporalOt(int id) =>
      '/inventario/salidas-temporales-ot/$id/cancelar';
  static String seriesDisponibles(int idCatalogo) =>
      '/inventario/salidas-temporales-ot/series-disponibles/$idCatalogo';
  static String stockDisponible(int idCatalogo) =>
      '/inventario/salidas-temporales-ot/stock-disponible/$idCatalogo';

  /// Endpoints de Catalogo
  static const String catalogo = '/catalogo';

  /// Endpoints de Ordenes de Trabajo
  static const String ordenesTrabajo = '/api/ordenes';
  static String ordenTrabajoById(int id) => '/api/ordenes/$id';
}
