import 'orden_trabajo.dart';

/// Entidad completa de orden de trabajo con todas sus relaciones
class OrdenTrabajoDetail {
  final int idOrden;
  final String codigo;
  final TipoOrden tipo;
  final EstadoOrden estado;
  final DateTime fechaCreacion;
  final DateTime? fechaAsignacion;
  final DateTime? fechaLlegada;
  final DateTime? fechaInicioTrabajo;
  final DateTime? fechaFinTrabajo;
  final ResultadoOrden? resultado;
  final String? observacionesTecnico;
  final String? notasCierre;
  final int? calificacionCliente;

  // Relaciones
  final ClienteInfo? cliente;
  final DireccionInfo? direccionServicio;
  final TecnicoInfo? tecnicoAsignado;
  final TicketInfo? ticket;
  final List<ActividadOrden> actividades;
  final List<MaterialOrden> materiales;
  final List<EvidenciaOrden> evidencias;
  final List<HistorialEstadoOrden> historicoEstados;

  const OrdenTrabajoDetail({
    required this.idOrden,
    required this.codigo,
    required this.tipo,
    required this.estado,
    required this.fechaCreacion,
    this.fechaAsignacion,
    this.fechaLlegada,
    this.fechaInicioTrabajo,
    this.fechaFinTrabajo,
    this.resultado,
    this.observacionesTecnico,
    this.notasCierre,
    this.calificacionCliente,
    this.cliente,
    this.direccionServicio,
    this.tecnicoAsignado,
    this.ticket,
    this.actividades = const [],
    this.materiales = const [],
    this.evidencias = const [],
    this.historicoEstados = const [],
  });

  String get tecnicoNombreCompleto {
    if (tecnicoAsignado == null) return 'Sin asignar';
    return '${tecnicoAsignado!.nombres} ${tecnicoAsignado!.apellidos}'.trim();
  }

  String get direccionCompleta {
    if (direccionServicio == null) return 'Sin direccion';
    final parts = <String>[];
    if (direccionServicio!.direccion != null) {
      parts.add(direccionServicio!.direccion!);
    }
    if (direccionServicio!.municipio != null) {
      parts.add(direccionServicio!.municipio!);
    }
    if (direccionServicio!.departamento != null) {
      parts.add(direccionServicio!.departamento!);
    }
    return parts.isEmpty ? 'Sin direccion' : parts.join(', ');
  }
}

/// Resultado de una orden de trabajo
enum ResultadoOrden {
  resuelto,
  noResuelto,
  requiereSegundaVisita,
  clienteAusente,
  accesoDenegado,
  falloEquipo,
}

extension ResultadoOrdenExtension on ResultadoOrden {
  String get value {
    switch (this) {
      case ResultadoOrden.resuelto:
        return 'RESUELTO';
      case ResultadoOrden.noResuelto:
        return 'NO_RESUELTO';
      case ResultadoOrden.requiereSegundaVisita:
        return 'REQUIERE_SEGUNDA_VISITA';
      case ResultadoOrden.clienteAusente:
        return 'CLIENTE_AUSENTE';
      case ResultadoOrden.accesoDenegado:
        return 'ACCESO_DENEGADO';
      case ResultadoOrden.falloEquipo:
        return 'FALLO_EQUIPO';
    }
  }

  String get label {
    switch (this) {
      case ResultadoOrden.resuelto:
        return 'Resuelto';
      case ResultadoOrden.noResuelto:
        return 'No Resuelto';
      case ResultadoOrden.requiereSegundaVisita:
        return 'Requiere Segunda Visita';
      case ResultadoOrden.clienteAusente:
        return 'Cliente Ausente';
      case ResultadoOrden.accesoDenegado:
        return 'Acceso Denegado';
      case ResultadoOrden.falloEquipo:
        return 'Fallo de Equipo';
    }
  }

  static ResultadoOrden? fromString(String? value) {
    if (value == null) return null;
    switch (value) {
      case 'RESUELTO':
        return ResultadoOrden.resuelto;
      case 'NO_RESUELTO':
        return ResultadoOrden.noResuelto;
      case 'REQUIERE_SEGUNDA_VISITA':
        return ResultadoOrden.requiereSegundaVisita;
      case 'CLIENTE_AUSENTE':
        return ResultadoOrden.clienteAusente;
      case 'ACCESO_DENEGADO':
        return ResultadoOrden.accesoDenegado;
      case 'FALLO_EQUIPO':
        return ResultadoOrden.falloEquipo;
      default:
        return null;
    }
  }
}

/// Informacion del cliente
class ClienteInfo {
  final int idCliente;
  final String? titular;
  final String? numeroContrato;
  final String? telefono1;
  final String? telefono2;
  final String? email;

  const ClienteInfo({
    required this.idCliente,
    this.titular,
    this.numeroContrato,
    this.telefono1,
    this.telefono2,
    this.email,
  });
}

/// Informacion de la direccion de servicio
class DireccionInfo {
  final int idDireccion;
  final String? direccion;
  final String? municipio;
  final String? departamento;
  final String? referencia;
  final double? latitud;
  final double? longitud;

  const DireccionInfo({
    required this.idDireccion,
    this.direccion,
    this.municipio,
    this.departamento,
    this.referencia,
    this.latitud,
    this.longitud,
  });
}

/// Informacion del tecnico asignado
class TecnicoInfo {
  final int idUsuario;
  final String? nombres;
  final String? apellidos;
  final String? email;
  final String? telefono;

  const TecnicoInfo({
    required this.idUsuario,
    this.nombres,
    this.apellidos,
    this.email,
    this.telefono,
  });

  String get nombreCompleto {
    return '${nombres ?? ''} ${apellidos ?? ''}'.trim();
  }
}

/// Informacion del ticket de origen
class TicketInfo {
  final int idTicket;
  final String? codigo;
  final String? severidad;
  final String? descripcionProblema;

  const TicketInfo({
    required this.idTicket,
    this.codigo,
    this.severidad,
    this.descripcionProblema,
  });
}

/// Actividad realizada en la orden
class ActividadOrden {
  final int idActividad;
  final String descripcion;
  final String? valorMedido;
  final bool completado;
  final DateTime fechaCreacion;

  const ActividadOrden({
    required this.idActividad,
    required this.descripcion,
    this.valorMedido,
    this.completado = false,
    required this.fechaCreacion,
  });
}

/// Material usado en la orden
class MaterialOrden {
  final int idMaterial;
  final String? sku;
  final String? nombre;
  final int cantidad;
  final String? numeroSerie;
  final double? costoUnitario;
  final DateTime? fechaUso;

  const MaterialOrden({
    required this.idMaterial,
    this.sku,
    this.nombre,
    required this.cantidad,
    this.numeroSerie,
    this.costoUnitario,
    this.fechaUso,
  });
}

/// Evidencia subida a la orden
class EvidenciaOrden {
  final int idEvidencia;
  final String? tipo;
  final String? url;
  final String? descripcion;
  final DateTime fechaSubida;

  const EvidenciaOrden({
    required this.idEvidencia,
    this.tipo,
    this.url,
    this.descripcion,
    required this.fechaSubida,
  });

  bool get esImagen {
    if (tipo == null) return false;
    return tipo!.toLowerCase().contains('image') ||
        tipo!.toLowerCase().contains('foto') ||
        tipo!.toLowerCase().contains('jpg') ||
        tipo!.toLowerCase().contains('png');
  }
}

/// Historial de cambio de estado
class HistorialEstadoOrden {
  final int idHistorial;
  final EstadoOrden estadoAnterior;
  final EstadoOrden estadoNuevo;
  final String? comentario;
  final DateTime fechaCambio;
  final String? usuarioNombre;

  const HistorialEstadoOrden({
    required this.idHistorial,
    required this.estadoAnterior,
    required this.estadoNuevo,
    this.comentario,
    required this.fechaCambio,
    this.usuarioNombre,
  });
}
