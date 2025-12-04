/// Estados posibles de una orden de trabajo
enum EstadoOrden {
  pendienteAsignacion,
  asignada,
  agendada,
  enRuta,
  enProgreso,
  enEsperaCliente,
  reprogramada,
  completada,
  cancelada,
}

/// Extension para obtener el valor string del estado
extension EstadoOrdenExtension on EstadoOrden {
  String get value {
    switch (this) {
      case EstadoOrden.pendienteAsignacion:
        return 'PENDIENTE_ASIGNACION';
      case EstadoOrden.asignada:
        return 'ASIGNADA';
      case EstadoOrden.agendada:
        return 'AGENDADA';
      case EstadoOrden.enRuta:
        return 'EN_RUTA';
      case EstadoOrden.enProgreso:
        return 'EN_PROGRESO';
      case EstadoOrden.enEsperaCliente:
        return 'EN_ESPERA_CLIENTE';
      case EstadoOrden.reprogramada:
        return 'REPROGRAMADA';
      case EstadoOrden.completada:
        return 'COMPLETADA';
      case EstadoOrden.cancelada:
        return 'CANCELADA';
    }
  }

  String get label {
    switch (this) {
      case EstadoOrden.pendienteAsignacion:
        return 'Pendiente Asignacion';
      case EstadoOrden.asignada:
        return 'Asignada';
      case EstadoOrden.agendada:
        return 'Agendada';
      case EstadoOrden.enRuta:
        return 'En Ruta';
      case EstadoOrden.enProgreso:
        return 'En Progreso';
      case EstadoOrden.enEsperaCliente:
        return 'En Espera Cliente';
      case EstadoOrden.reprogramada:
        return 'Reprogramada';
      case EstadoOrden.completada:
        return 'Completada';
      case EstadoOrden.cancelada:
        return 'Cancelada';
    }
  }

  static EstadoOrden fromString(String value) {
    switch (value) {
      case 'PENDIENTE_ASIGNACION':
        return EstadoOrden.pendienteAsignacion;
      case 'ASIGNADA':
        return EstadoOrden.asignada;
      case 'AGENDADA':
        return EstadoOrden.agendada;
      case 'EN_RUTA':
        return EstadoOrden.enRuta;
      case 'EN_PROGRESO':
        return EstadoOrden.enProgreso;
      case 'EN_ESPERA_CLIENTE':
        return EstadoOrden.enEsperaCliente;
      case 'REPROGRAMADA':
        return EstadoOrden.reprogramada;
      case 'COMPLETADA':
        return EstadoOrden.completada;
      case 'CANCELADA':
        return EstadoOrden.cancelada;
      default:
        return EstadoOrden.pendienteAsignacion;
    }
  }
}

/// Tipos de orden de trabajo
enum TipoOrden {
  incidencia,
  instalacion,
  mantenimiento,
  reubicacion,
  retiro,
  mejora,
}

/// Extension para obtener el valor string del tipo
extension TipoOrdenExtension on TipoOrden {
  String get value {
    switch (this) {
      case TipoOrden.incidencia:
        return 'INCIDENCIA';
      case TipoOrden.instalacion:
        return 'INSTALACION';
      case TipoOrden.mantenimiento:
        return 'MANTENIMIENTO';
      case TipoOrden.reubicacion:
        return 'REUBICACION';
      case TipoOrden.retiro:
        return 'RETIRO';
      case TipoOrden.mejora:
        return 'MEJORA';
    }
  }

  String get label {
    switch (this) {
      case TipoOrden.incidencia:
        return 'Incidencia';
      case TipoOrden.instalacion:
        return 'Instalacion';
      case TipoOrden.mantenimiento:
        return 'Mantenimiento';
      case TipoOrden.reubicacion:
        return 'Reubicacion';
      case TipoOrden.retiro:
        return 'Retiro';
      case TipoOrden.mejora:
        return 'Mejora';
    }
  }

  static TipoOrden fromString(String value) {
    switch (value) {
      case 'INCIDENCIA':
        return TipoOrden.incidencia;
      case 'INSTALACION':
        return TipoOrden.instalacion;
      case 'MANTENIMIENTO':
        return TipoOrden.mantenimiento;
      case 'REUBICACION':
        return TipoOrden.reubicacion;
      case 'RETIRO':
        return TipoOrden.retiro;
      case 'MEJORA':
        return TipoOrden.mejora;
      default:
        return TipoOrden.incidencia;
    }
  }
}

/// Entidad de orden de trabajo
class OrdenTrabajo {
  final int idOrden;
  final String codigo;
  final TipoOrden tipo;
  final EstadoOrden estado;
  final String? clienteTitular;
  final String? clienteTelefono;
  final String? direccion;
  final String? municipio;
  final String? tecnicoNombres;
  final String? tecnicoApellidos;
  final DateTime fechaCreacion;

  const OrdenTrabajo({
    required this.idOrden,
    required this.codigo,
    required this.tipo,
    required this.estado,
    this.clienteTitular,
    this.clienteTelefono,
    this.direccion,
    this.municipio,
    this.tecnicoNombres,
    this.tecnicoApellidos,
    required this.fechaCreacion,
  });

  /// Obtiene el nombre completo del tecnico asignado
  String get tecnicoNombreCompleto {
    if (tecnicoNombres == null && tecnicoApellidos == null) {
      return 'Sin asignar';
    }
    return '${tecnicoNombres ?? ''} ${tecnicoApellidos ?? ''}'.trim();
  }

  /// Obtiene la direccion completa con municipio
  String get direccionCompleta {
    if (direccion == null && municipio == null) {
      return 'Sin direccion';
    }
    final parts = <String>[];
    if (direccion != null) parts.add(direccion!);
    if (municipio != null) parts.add(municipio!);
    return parts.join(', ');
  }
}

/// Respuesta paginada de ordenes
class OrdenesResponse {
  final List<OrdenTrabajo> ordenes;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const OrdenesResponse({
    required this.ordenes,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  bool get hasMore => page < totalPages;
}
