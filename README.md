# AFIS App - Flutter Mobile Application

## Descripcion General

**AFIS App** es la aplicacion movil del sistema ERP AFIS para gestion de operaciones de telecomunicaciones/ISP. Es el companero movil del frontend Angular y backend NestJS ubicados en el directorio padre `afis/`.

**Stack Tecnologico:**
- Flutter 3.10+ con Dart
- Material Design 3
- Riverpod (State Management)
- Clean Architecture
- GoRouter (Navegacion)

---

## Comandos Esenciales

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en modo debug
flutter run

# Ejecutar en dispositivo especifico
flutter devices                    # Ver dispositivos disponibles
flutter run -d <device_id>

# Analizar codigo
flutter analyze

# Ejecutar tests
flutter test
flutter test test/widget_test.dart  # Test especifico

# Build para release
flutter build apk                   # Android APK
flutter build appbundle             # Android App Bundle
flutter build ios                   # iOS
flutter build web                   # Web
```

---

## Arquitectura

### Clean Architecture + Feature-Based Organization

El proyecto sigue **Clean Architecture** con organizacion basada en features, recomendada por la comunidad Flutter y el equipo de desarrollo.

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  (Pages, Widgets, Providers - UI y State Management)        │
├─────────────────────────────────────────────────────────────┤
│                      DOMAIN LAYER                            │
│  (Entities, Repositories Interfaces, Use Cases)             │
├─────────────────────────────────────────────────────────────┤
│                       DATA LAYER                             │
│  (Models, Datasources, Repository Implementations)          │
└─────────────────────────────────────────────────────────────┘
```

**Principios:**
- **Separation of Concerns**: Cada capa tiene responsabilidad unica
- **Dependency Inversion**: Capas superiores no dependen de implementaciones
- **Single Responsibility**: Cada clase hace una sola cosa
- **Testability**: Facil de testear con mocks

---

## Estructura de Carpetas

```
lib/
├── main.dart                      # Entry point de la aplicacion
├── home_screen.dart               # Pantalla principal con BottomNavBar
│
├── core/                          # Configuracion y servicios compartidos
│   ├── config/
│   │   └── api_config.dart        # URLs y endpoints del API
│   ├── network/
│   │   ├── dio_client.dart        # Cliente HTTP (Dio)
│   │   └── api_interceptor.dart   # Interceptor JWT automatico
│   ├── router/
│   │   └── app_router.dart        # Configuracion de rutas (GoRouter)
│   ├── storage/
│   │   └── secure_storage.dart    # Almacenamiento seguro (tokens)
│   └── theme/
│       ├── app_colors.dart        # Paleta de colores
│       ├── app_theme.dart         # Temas Light/Dark
│       └── theme_provider.dart    # Provider del tema
│
├── features/                      # Features modulares (Clean Architecture)
│   └── auth/                      # Modulo de autenticacion
│       ├── data/                  # CAPA DE DATOS
│       │   ├── datasources/       # Fuentes de datos (API, local)
│       │   ├── models/            # Modelos con serializacion JSON
│       │   └── repositories/      # Implementacion de repositorios
│       ├── domain/                # CAPA DE DOMINIO
│       │   ├── entities/          # Entidades puras del negocio
│       │   └── repositories/      # Interfaces abstractas
│       └── presentation/          # CAPA DE PRESENTACION
│           ├── pages/             # Pantallas completas
│           ├── providers/         # Riverpod providers y notifiers
│           └── widgets/           # Widgets reutilizables
│
└── tabs/                          # Tabs del BottomNavBar
    ├── inicio_tab.dart
    ├── inventario_tab.dart
    ├── ordenes_tab.dart
    └── perfil_tab.dart
```

---

## Guia para Crear Nuevos Features

### Paso 1: Crear estructura de carpetas

```bash
mkdir -p lib/features/[nombre_feature]/data/datasources
mkdir -p lib/features/[nombre_feature]/data/models
mkdir -p lib/features/[nombre_feature]/data/repositories
mkdir -p lib/features/[nombre_feature]/domain/entities
mkdir -p lib/features/[nombre_feature]/domain/repositories
mkdir -p lib/features/[nombre_feature]/presentation/pages
mkdir -p lib/features/[nombre_feature]/presentation/providers
mkdir -p lib/features/[nombre_feature]/presentation/widgets
```

### Paso 2: Crear Entity (Domain Layer)

```dart
// lib/features/inventario/domain/entities/producto.dart
import 'package:equatable/equatable.dart';

class Producto extends Equatable {
  final int id;
  final String nombre;
  final String codigo;
  final double precio;
  final int stock;

  const Producto({
    required this.id,
    required this.nombre,
    required this.codigo,
    required this.precio,
    required this.stock,
  });

  @override
  List<Object?> get props => [id, nombre, codigo, precio, stock];
}
```

### Paso 3: Crear Repository Interface (Domain Layer)

```dart
// lib/features/inventario/domain/repositories/producto_repository.dart
import 'package:dartz/dartz.dart';
import '../entities/producto.dart';

abstract class ProductoRepository {
  Future<Either<String, List<Producto>>> getProductos();
  Future<Either<String, Producto>> getProductoById(int id);
  Future<Either<String, Producto>> createProducto(Producto producto);
  Future<Either<String, Producto>> updateProducto(Producto producto);
  Future<Either<String, void>> deleteProducto(int id);
}
```

### Paso 4: Crear Model (Data Layer)

```dart
// lib/features/inventario/data/models/producto_model.dart
import '../../domain/entities/producto.dart';

class ProductoModel extends Producto {
  const ProductoModel({
    required super.id,
    required super.nombre,
    required super.codigo,
    required super.precio,
    required super.stock,
  });

  factory ProductoModel.fromJson(Map<String, dynamic> json) {
    return ProductoModel(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      codigo: json['codigo'] as String,
      precio: (json['precio'] as num).toDouble(),
      stock: json['stock'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'codigo': codigo,
      'precio': precio,
      'stock': stock,
    };
  }
}
```

### Paso 5: Crear Datasource (Data Layer)

```dart
// lib/features/inventario/data/datasources/producto_remote_datasource.dart
import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/producto_model.dart';

abstract class ProductoRemoteDataSource {
  Future<List<ProductoModel>> getProductos();
  Future<ProductoModel> getProductoById(int id);
}

class ProductoRemoteDataSourceImpl implements ProductoRemoteDataSource {
  final Dio _dio = DioClient.instance;

  @override
  Future<List<ProductoModel>> getProductos() async {
    final response = await _dio.get('/productos');
    // IMPORTANTE: Endpoints paginados tienen doble 'data'
    // Estructura: { data: { data: [...], total, page, limit } }
    final List<dynamic> items = response.data['data']['data'];
    return items.map((json) => ProductoModel.fromJson(json)).toList();
  }

  @override
  Future<ProductoModel> getProductoById(int id) async {
    final response = await _dio.get('/productos/$id');
    // Endpoints individuales tienen un solo 'data'
    // Estructura: { data: {...} }
    return ProductoModel.fromJson(response.data['data']);
  }
}
```

### Paso 6: Crear Repository Implementation (Data Layer)

```dart
// lib/features/inventario/data/repositories/producto_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../domain/entities/producto.dart';
import '../../domain/repositories/producto_repository.dart';
import '../datasources/producto_remote_datasource.dart';

class ProductoRepositoryImpl implements ProductoRepository {
  final ProductoRemoteDataSource _remoteDataSource;

  ProductoRepositoryImpl({ProductoRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? ProductoRemoteDataSourceImpl();

  @override
  Future<Either<String, List<Producto>>> getProductos() async {
    try {
      final productos = await _remoteDataSource.getProductos();
      return Right(productos);
    } catch (e) {
      return Left(e.toString());
    }
  }

  // ... implementar otros metodos
}
```

### Paso 7: Crear Provider (Presentation Layer)

```dart
// lib/features/inventario/presentation/providers/producto_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/producto_repository_impl.dart';
import '../../domain/entities/producto.dart';
import '../../domain/repositories/producto_repository.dart';

// Repository Provider
final productoRepositoryProvider = Provider<ProductoRepository>((ref) {
  return ProductoRepositoryImpl();
});

// State class
class ProductoState {
  final List<Producto> productos;
  final bool isLoading;
  final String? error;

  const ProductoState({
    this.productos = const [],
    this.isLoading = false,
    this.error,
  });

  ProductoState copyWith({
    List<Producto>? productos,
    bool? isLoading,
    String? error,
  }) {
    return ProductoState(
      productos: productos ?? this.productos,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Notifier
class ProductoNotifier extends StateNotifier<ProductoState> {
  final ProductoRepository _repository;

  ProductoNotifier(this._repository) : super(const ProductoState());

  Future<void> loadProductos() async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getProductos();

    result.fold(
      (error) => state = state.copyWith(isLoading: false, error: error),
      (productos) => state = state.copyWith(isLoading: false, productos: productos),
    );
  }
}

// Main Provider
final productoProvider = StateNotifierProvider<ProductoNotifier, ProductoState>((ref) {
  final repository = ref.watch(productoRepositoryProvider);
  return ProductoNotifier(repository);
});
```

### Paso 8: Crear Page (Presentation Layer)

```dart
// lib/features/inventario/presentation/pages/productos_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/producto_provider.dart';

class ProductosPage extends ConsumerStatefulWidget {
  const ProductosPage({super.key});

  @override
  ConsumerState<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends ConsumerState<ProductosPage> {
  @override
  void initState() {
    super.initState();
    // Cargar datos al iniciar
    Future.microtask(() {
      ref.read(productoProvider.notifier).loadProductos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productoProvider);

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(child: Text('Error: ${state.error}'));
    }

    return ListView.builder(
      itemCount: state.productos.length,
      itemBuilder: (context, index) {
        final producto = state.productos[index];
        return ListTile(
          title: Text(producto.nombre),
          subtitle: Text(producto.codigo),
          trailing: Text('\$${producto.precio}'),
        );
      },
    );
  }
}
```

---

## Convenciones de Codigo

### Nombres de Archivos
- Usar `snake_case` para todos los archivos
- Sufijos descriptivos obligatorios:

| Tipo | Sufijo | Ejemplo |
|------|--------|---------|
| Pagina | `_page.dart` | `login_page.dart` |
| Widget | `_widget.dart` | `custom_button_widget.dart` |
| Provider | `_provider.dart` | `auth_provider.dart` |
| Repository | `_repository.dart` | `user_repository.dart` |
| Repository Impl | `_repository_impl.dart` | `user_repository_impl.dart` |
| Datasource | `_datasource.dart` | `auth_remote_datasource.dart` |
| Model | `_model.dart` | `user_model.dart` |
| Entity | `.dart` (sin sufijo) | `user.dart` |

### Nombres de Clases
- Usar `PascalCase`
- Sufijos que coincidan con el tipo de archivo

```dart
// Correcto
class LoginPage extends ConsumerStatefulWidget { }
class AuthProvider extends StateNotifier<AuthState> { }
class UserModel extends User { }
class UserRepositoryImpl implements UserRepository { }

// Incorrecto
class loginPage { }        // No PascalCase
class Auth { }             // Sin sufijo descriptivo
```

### Variables y Metodos
- Usar `camelCase`
- Prefijo `_` para privados
- Nombres descriptivos

```dart
// Correcto
final _emailController = TextEditingController();
String? _validateEmail(String? value) { }
Future<void> _handleLogin() async { }

// Incorrecto
final ec = TextEditingController();  // No descriptivo
String? validate(String? v) { }       // Muy generico
```

### Providers
- Sufijo `Provider` obligatorio
- Nombres descriptivos del proposito

```dart
// Providers base
final authRepositoryProvider = Provider<AuthRepository>((ref) => ...);

// StateNotifierProviders
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => ...);

// Providers derivados
final currentUserProvider = Provider<User?>((ref) => ...);
final isAuthenticatedProvider = Provider<bool>((ref) => ...);
```

---

## State Management con Riverpod

### Tipos de Providers

```dart
// 1. Provider - Valor inmutable o singleton
final dioClientProvider = Provider<Dio>((ref) => DioClient.instance);

// 2. StateProvider - Estado simple mutable
final counterProvider = StateProvider<int>((ref) => 0);

// 3. StateNotifierProvider - Estado complejo con logica
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

// 4. FutureProvider - Datos asincronos
final userProvider = FutureProvider<User>((ref) async {
  return await ref.watch(userRepositoryProvider).getCurrentUser();
});

// 5. StreamProvider - Streams reactivos
final messagesProvider = StreamProvider<List<Message>>((ref) {
  return ref.watch(chatRepositoryProvider).messagesStream;
});
```

### Patron de Estado Inmutable

```dart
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

  // SIEMPRE usar copyWith para crear nuevos estados
  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,  // Puede ser null intencionalmente
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
```

### Uso en Widgets

```dart
// ConsumerWidget - Para widgets sin estado
class UserAvatar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return CircleAvatar(child: Text(user?.nombres ?? '?'));
  }
}

// ConsumerStatefulWidget - Para widgets con estado local
class LoginPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);  // Reactivo

    // Para acciones, usar ref.read()
    onPressed: () => ref.read(authProvider.notifier).login(email, password);
  }
}
```

---

## Networking y API

### Configuracion

```dart
// lib/core/config/api_config.dart
class ApiConfig {
  static const String baseUrl = 'https://api.example.com';
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Endpoints
  static const String login = '/auth/sign-in';
  static const String forgotPassword = '/auth/forgot-password';
  // ... mas endpoints
}
```

### Cliente HTTP (Dio)

```dart
// lib/core/network/dio_client.dart
class DioClient {
  static Dio? _dio;

  static Dio get instance {
    _dio ??= _createDio();
    return _dio!;
  }

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: Duration(milliseconds: ApiConfig.connectTimeout),
      receiveTimeout: Duration(milliseconds: ApiConfig.receiveTimeout),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(AuthInterceptor());
    return dio;
  }
}
```

### Interceptor JWT

```dart
// lib/core/network/api_interceptor.dart
class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(RequestOptions options, handler) async {
    final token = await SecureStorageService.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, handler) {
    if (err.response?.statusCode == 401) {
      // Token expirado - limpiar y redirigir a login
      SecureStorageService.clearAll();
    }
    return handler.next(err);
  }
}
```

### Estructura de Respuestas del Backend (IMPORTANTE)

El backend AFIS envuelve las respuestas en objetos `data`. **Esto puede generar multiples niveles de anidacion**:

```dart
// Respuesta tipica de un endpoint individual:
{
  "status": true,
  "data": {
    "id": 1,
    "nombre": "Producto"
  }
}
// Acceso: response.data['data']

// Respuesta tipica de endpoints PAGINADOS (doble data):
{
  "status": true,
  "data": {
    "data": [           // <-- Lista de items dentro de otro data
      {"id": 1, ...},
      {"id": 2, ...}
    ],
    "total": 100,
    "page": 1,
    "limit": 10
  }
}
// Acceso a items: response.data['data']['data']
// Acceso a paginacion: response.data['data']['total']
```

**REGLA**: Siempre verificar la estructura de respuesta del endpoint con `print(response.data)` antes de implementar el parsing. Los endpoints paginados suelen tener estructura `{data: {data: [...], total, page}}`.

### Manejo de Errores con Either

```dart
// Siempre retornar Either<Error, Success>
Future<Either<String, User>> login(String email, String password) async {
  try {
    final response = await _dio.post('/auth/login', data: {...});
    return Right(UserModel.fromJson(response.data));
  } on DioException catch (e) {
    return Left(_handleError(e));
  } catch (e) {
    return Left('Error inesperado: $e');
  }
}

// Uso
final result = await repository.login(email, password);
result.fold(
  (error) => showError(error),      // Left = Error
  (user) => navigateToHome(user),   // Right = Exito
);
```

---

## Navegacion con GoRouter

### Configuracion de Rutas

```dart
// lib/core/router/app_router.dart
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
                          state.matchedLocation.startsWith('/forgot');

      // No autenticado + ruta protegida = ir a login
      if (!isAuthenticated && !isAuthRoute) return '/login';

      // Autenticado + ruta de auth = ir a home
      if (isAuthenticated && isAuthRoute) return '/home';

      return null; // No redirigir
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordPage()),
      GoRoute(
        path: '/reset-password/:token',
        builder: (_, state) => ResetPasswordPage(
          token: state.pathParameters['token']!,
        ),
      ),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    ],
  );
});
```

### Navegacion en Codigo

```dart
import 'package:go_router/go_router.dart';

// Navegar a ruta
context.go('/home');

// Navegar con parametros
context.go('/reset-password/abc123');

// Push (agrega al stack)
context.push('/detalle');

// Pop (volver atras)
context.pop();

// Reemplazar ruta actual
context.pushReplacement('/home');
```

---

## Tema y Estilos

### Paleta de Colores

```dart
// lib/core/theme/app_colors.dart
class AppColors {
  // Colores de marca
  static const Color primary = Color(0xFF8E54E9);
  static const Color secondary = Color(0xFFF56F4B);

  // Colores de estado
  static const Color success = Color(0xFF26BF94);
  static const Color warning = Color(0xFFF5B849);
  static const Color info = Color(0xFF49B6F5);
  static const Color danger = Color(0xFFE6533C);

  // Light mode
  static const Color backgroundLight = Color(0xFFF2F4F7);
  static const Color textPrimaryLight = Color(0xFF1B2C3F);

  // Dark mode
  static const Color backgroundDark = Color(0xFF262C3C);
  static const Color textPrimaryDark = Color(0xB3FFFFFF);
}
```

### Uso de Colores

```dart
// CORRECTO - Usar colores del tema
Container(
  color: Theme.of(context).colorScheme.primary,
)

// CORRECTO - Usar AppColors para casos especificos
Container(
  color: AppColors.success,  // Color de estado
)

// INCORRECTO - Hardcodear colores
Container(
  color: Color(0xFF8E54E9),  // NO hacer esto
)
```

### Toggle de Tema

```dart
// Cambiar tema
ref.read(themeModeProvider.notifier).state = ThemeMode.dark;

// Leer tema actual
final currentTheme = ref.watch(themeModeProvider);
```

---

## Testing

### Estructura de Tests

```
test/
├── unit/                    # Tests unitarios
│   ├── features/
│   │   └── auth/
│   │       ├── data/
│   │       └── domain/
│   └── core/
├── widget/                  # Tests de widgets
│   └── features/
│       └── auth/
│           └── presentation/
└── integration/             # Tests de integracion
```

### Test Unitario de Repository

```dart
// test/unit/features/auth/data/auth_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthDataSource mockDataSource;

  setUp(() {
    mockDataSource = MockAuthDataSource();
    repository = AuthRepositoryImpl(remoteDataSource: mockDataSource);
  });

  group('login', () {
    test('should return User on successful login', () async {
      // Arrange
      when(() => mockDataSource.login(any(), any()))
          .thenAnswer((_) async => testLoginResponse);

      // Act
      final result = await repository.login('test@test.com', 'password');

      // Assert
      expect(result.isRight(), true);
    });
  });
}
```

### Test de Widget

```dart
// test/widget/features/auth/presentation/login_page_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('LoginPage shows email and password fields', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LoginPage()),
      ),
    );

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Correo electronico'), findsOneWidget);
    expect(find.text('Contrasena'), findsOneWidget);
  });
}
```

---

## Dependencias

### Dependencias Principales

```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.6.1

  # Networking
  dio: ^5.4.0

  # Storage
  flutter_secure_storage: ^9.2.2
  shared_preferences: ^2.2.3

  # Navigation
  go_router: ^14.2.0

  # Utilities
  equatable: ^2.0.7          # Comparacion de objetos
  dartz: ^0.10.1             # Either pattern

  # UI
  cupertino_icons: ^1.0.8
```

### Agregar Nuevas Dependencias

1. Agregar a `pubspec.yaml`
2. Ejecutar `flutter pub get`
3. Documentar en esta seccion si es dependencia importante

---

## Reglas y Directrices

### OBLIGATORIO

1. **Seguir Clean Architecture** para todos los features
2. **Usar Riverpod** para state management (no Provider, no BLoC)
3. **Usar Either** para manejo de errores en repositorios
4. **Usar GoRouter** para navegacion
5. **Extender de Equatable** en entities
6. **Separar Model de Entity** (Model = JSON, Entity = Dominio)
7. **ConsumerWidget/ConsumerStatefulWidget** en lugar de StatelessWidget/StatefulWidget
8. **Documentar** providers publicos con comentarios

### PROHIBIDO

1. **NO usar setState()** para estado compartido (solo para estado UI local)
2. **NO hardcodear colores** - usar AppColors o Theme
3. **NO hardcodear strings de API** - usar ApiConfig
4. **NO llamar API directamente en widgets** - usar repositorios
5. **NO ignorar errores** - siempre manejar con Either o try/catch
6. **NO crear archivos sin sufijos** apropiados (_page, _provider, etc.)

### RECOMENDADO

1. Crear widgets reutilizables en `presentation/widgets/`
2. Usar `ref.watch()` para valores reactivos, `ref.read()` para acciones
3. Implementar `copyWith()` en todas las clases de estado
4. Agregar validacion en formularios
5. Mostrar loading states y errores al usuario
6. Escribir tests para logica de negocio critica

---

## Estructura de Features

### Estado de Features

```
features/
├── auth/          # COMPLETADO - Login, logout, cambio contrasena
├── ordenes_ot/    # COMPLETADO - Salidas temporales OT (crear, listar, detalle, cancelar)
├── inventario/    # PENDIENTE - Gestion de productos y stock
├── ordenes/       # PENDIENTE - Ordenes de trabajo (Proximamente en UI)
├── clientes/      # PENDIENTE - Gestion de clientes
├── tickets/       # PENDIENTE - Sistema de tickets
└── dashboard/     # PENDIENTE - Metricas y graficos
```

### Prioridad de Implementacion

1. **inventario/** - Productos, stock, movimientos
2. **ordenes/** - Ordenes de trabajo, asignacion
3. **clientes/** - CRUD de clientes
4. **tickets/** - Sistema de soporte
5. **dashboard/** - Visualizaciones

---

## Relacion con Sistema AFIS

Este proyecto se integra con:
- **Backend**: `afis-bk/` - NestJS API
- **Frontend Web**: `afis/` - Angular

**API Base URL**: Configurado en `lib/core/config/api_config.dart`

**Endpoints principales**:
- Auth: `/auth/*`
- Inventario: `/inventario/*`
- Clientes: `/clientes/*`
- Ordenes: `/ordenes-trabajo/*`

Ver documentacion del backend en `afis-bk/CLAUDE.md` para detalles de endpoints.

---

## Contacto y Soporte

Para dudas sobre arquitectura o desarrollo, consultar:
1. Este README
2. Documentacion de Flutter: https://docs.flutter.dev
3. Documentacion de Riverpod: https://riverpod.dev
4. Ejemplos en `features/auth/` como referencia

---

*Ultima actualizacion: Diciembre 2024*
*Version de Flutter: 3.10+*
*Arquitectura: Clean Architecture + Riverpod*
