import '../../domain/entities/orden_trabajo.dart';

/// Modelo de orden de trabajo para deserializacion JSON
class OrdenTrabajoModel extends OrdenTrabajo {
  const OrdenTrabajoModel({
    required super.idOrden,
    required super.codigo,
    required super.tipo,
    required super.estado,
    super.clienteTitular,
    super.clienteTelefono,
    super.direccion,
    super.municipio,
    super.tecnicoNombres,
    super.tecnicoApellidos,
    required super.fechaCreacion,
  });

  /// Crea una instancia desde JSON
  factory OrdenTrabajoModel.fromJson(Map<String, dynamic> json) {
    // Extraer datos del cliente
    final cliente = json['cliente'] as Map<String, dynamic>?;
    final clienteTitular = cliente?['titular'] as String?;
    final clienteTelefono = cliente?['telefono1'] as String?;

    // Extraer datos de la direccion
    final direccionServicio = json['direccion_servicio'] as Map<String, dynamic>?;
    final direccion = direccionServicio?['direccion'] as String?;
    final municipioData = direccionServicio?['municipio'] as Map<String, dynamic>?;
    final municipio = municipioData?['nombre'] as String?;

    // Extraer datos del tecnico
    final tecnico = json['tecnico_asignado'] as Map<String, dynamic>?;
    final tecnicoNombres = tecnico?['nombres'] as String?;
    final tecnicoApellidos = tecnico?['apellidos'] as String?;

    return OrdenTrabajoModel(
      idOrden: json['id_orden'] as int,
      codigo: json['codigo'] as String,
      tipo: TipoOrdenExtension.fromString(json['tipo'] as String),
      estado: EstadoOrdenExtension.fromString(json['estado'] as String),
      clienteTitular: clienteTitular,
      clienteTelefono: clienteTelefono,
      direccion: direccion,
      municipio: municipio,
      tecnicoNombres: tecnicoNombres,
      tecnicoApellidos: tecnicoApellidos,
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
    );
  }
}

/// Respuesta paginada de ordenes para deserializacion
class OrdenesResponseModel {
  final List<OrdenTrabajoModel> ordenes;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const OrdenesResponseModel({
    required this.ordenes,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  /// Crea una instancia desde JSON
  factory OrdenesResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List<dynamic>;
    final meta = json['meta'] as Map<String, dynamic>;

    return OrdenesResponseModel(
      ordenes: data
          .map((e) => OrdenTrabajoModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: meta['total'] as int,
      page: meta['page'] as int,
      limit: meta['limit'] as int,
      totalPages: meta['totalPages'] as int,
    );
  }

  /// Convierte a entidad de dominio
  OrdenesResponse toEntity() {
    return OrdenesResponse(
      ordenes: ordenes,
      total: total,
      page: page,
      limit: limit,
      totalPages: totalPages,
    );
  }
}
