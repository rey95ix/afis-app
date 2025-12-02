import 'package:equatable/equatable.dart';

/// Entidad de usuario del dominio
class User extends Equatable {
  final int idUsuario;
  final String usuario;
  final String nombres;
  final String apellidos;
  final int idSucursal;
  final String token;
  final String estado;
  final int idRol;

  const User({
    required this.idUsuario,
    required this.usuario,
    required this.nombres,
    required this.apellidos,
    required this.idSucursal,
    required this.token,
    required this.estado,
    required this.idRol,
  });

  String get nombreCompleto => '$nombres $apellidos';

  bool get isActive => estado == 'ACTIVO';

  @override
  List<Object?> get props => [
        idUsuario,
        usuario,
        nombres,
        apellidos,
        idSucursal,
        token,
        estado,
        idRol,
      ];
}
