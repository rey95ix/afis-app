import '../../domain/entities/user.dart';

/// Modelo de usuario para serialización/deserialización
class UserModel extends User {
  const UserModel({
    required super.idUsuario,
    required super.usuario,
    required super.nombres,
    required super.apellidos,
    required super.idSucursal,
    required super.token,
    required super.estado,
    required super.idRol,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUsuario: json['id_usuario'] as int? ?? 0,
      usuario: json['usuario'] as String? ?? '',
      nombres: json['nombres'] as String? ?? '',
      apellidos: json['apellidos'] as String? ?? '',
      idSucursal: json['id_sucursal'] as int? ?? 0,
      token: json['token'] as String? ?? '',
      estado: json['estado'] as String? ?? '',
      idRol: json['id_rol'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_usuario': idUsuario,
      'usuario': usuario,
      'nombres': nombres,
      'apellidos': apellidos,
      'id_sucursal': idSucursal,
      'token': token,
      'estado': estado,
      'id_rol': idRol,
    };
  }

  factory UserModel.fromEntity(User user) {
    return UserModel(
      idUsuario: user.idUsuario,
      usuario: user.usuario,
      nombres: user.nombres,
      apellidos: user.apellidos,
      idSucursal: user.idSucursal,
      token: user.token,
      estado: user.estado,
      idRol: user.idRol,
    );
  }
}
