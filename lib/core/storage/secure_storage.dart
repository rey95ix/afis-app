import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Servicio para almacenamiento seguro de datos sensibles
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'current_user';

  /// Guardar token de autenticación
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Obtener token de autenticación
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Guardar datos del usuario
  static Future<void> saveUser(Map<String, dynamic> user) async {
    await _storage.write(key: _userKey, value: jsonEncode(user));
  }

  /// Obtener datos del usuario
  static Future<Map<String, dynamic>?> getUser() async {
    final userString = await _storage.read(key: _userKey);
    if (userString != null) {
      return jsonDecode(userString) as Map<String, dynamic>;
    }
    return null;
  }

  /// Limpiar todos los datos (logout)
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Verificar si hay token guardado
  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
