import '../../domain/entities/orden_trabajo.dart';
import '../../domain/entities/orden_trabajo_detail.dart';

/// Modelo de orden de trabajo detallada para deserializacion JSON
class OrdenTrabajoDetailModel extends OrdenTrabajoDetail {
  const OrdenTrabajoDetailModel({
    required super.idOrden,
    required super.codigo,
    required super.tipo,
    required super.estado,
    required super.fechaCreacion,
    super.fechaAsignacion,
    super.fechaLlegada,
    super.fechaInicioTrabajo,
    super.fechaFinTrabajo,
    super.resultado,
    super.observacionesTecnico,
    super.notasCierre,
    super.calificacionCliente,
    super.cliente,
    super.direccionServicio,
    super.tecnicoAsignado,
    super.ticket,
    super.actividades = const [],
    super.materiales = const [],
    super.evidencias = const [],
    super.historicoEstados = const [],
  });

  factory OrdenTrabajoDetailModel.fromJson(Map<String, dynamic> json) {
    print("llegamos aquqi");
    // Parsear cliente
    ClienteInfo? cliente;
    if (json['cliente'] != null) {
      final c = json['cliente'] as Map<String, dynamic>;
      cliente = ClienteInfo(
        idCliente: c['id_cliente'] as int,
        titular: c['titular'] as String?,
        numeroContrato: c['numero_contrato'] as String?,
        telefono1: c['telefono1'] as String?,
        telefono2: c['telefono2'] as String?,
        email: c['email'] as String?,
      );
    }
    print("llegamos aquqi2");

    // Parsear direccion de servicio
    DireccionInfo? direccion;
    if (json['direccion_servicio'] != null) {
      final d = json['direccion_servicio'] as Map<String, dynamic>;
      final municipio = d['municipio'] as Map<String, dynamic>?;
      final departamento = municipio?['departamento'] as Map<String, dynamic>?;
      direccion = DireccionInfo(
        idDireccion: d['id_cliente_direccion'] as int,
        direccion: d['direccion'] as String?,
        municipio: municipio?['nombre'] as String?,
        departamento: departamento?['nombre'] as String?,
        referencia: d['referencia'] as String?,
        latitud: (d['latitud'] as num?)?.toDouble(),
        longitud: (d['longitud'] as num?)?.toDouble(),
      );
    }
    print("llegamos aquqi3");

    // Parsear tecnico asignado
    TecnicoInfo? tecnico;
    if (json['tecnico_asignado'] != null) {
      final t = json['tecnico_asignado'] as Map<String, dynamic>;
      tecnico = TecnicoInfo(
        idUsuario: t['id_usuario'] as int,
        nombres: t['nombres'] as String?,
        apellidos: t['apellidos'] as String?,
        email: t['email'] as String?,
        telefono: t['telefono'] as String?,
      );
    }

    print("llegamos aquqi4");
    // Parsear ticket
    TicketInfo? ticket;
    if (json['ticket'] != null) {
      final tk = json['ticket'] as Map<String, dynamic>;
      ticket = TicketInfo(
        idTicket: tk['id_ticket'] as int,
        codigo: tk['codigo'] as String?,
        severidad: tk['severidad'] as String?,
        descripcionProblema: tk['descripcion_problema'] as String?,
      );
    }
    print("llegamos aquqi5");

    // Parsear actividades
    final actividades = <ActividadOrden>[];
    if (json['actividades'] != null) {
      for (final a in json['actividades'] as List) {
        final act = a as Map<String, dynamic>;
        actividades.add(
          ActividadOrden(
            idActividad: act['id_actividad'] as int,
            descripcion: act['descripcion'] as String? ?? '',
            valorMedido: act['valor_medido'] as String?,
            completado: act['completado'] as bool? ?? false,
            fechaCreacion: DateTime.parse(act['fecha_creacion'] as String),
          ),
        );
      }
    }
    print("llegamos aquqi6");

    // Parsear materiales
    final materiales = <MaterialOrden>[];
    if (json['materiales'] != null) {
      for (final m in json['materiales'] as List) {
        final mat = m as Map<String, dynamic>;
        final catalogo = mat['catalogo'] as Map<String, dynamic>?;
        final serie = mat['serie'] as Map<String, dynamic>?;
        materiales.add(
          MaterialOrden(
            idMaterial: mat['id_material_orden'] as int,
            sku: catalogo?['codigo'] as String?,
            nombre: catalogo?['nombre'] as String?,
            cantidad: mat['cantidad'] as int? ?? 1,
            numeroSerie: serie?['numero_serie'] as String?,
            costoUnitario: (mat['costo_unitario'] as num?)?.toDouble(),
            fechaUso: mat['fecha_uso'] != null
                ? DateTime.parse(mat['fecha_uso'] as String)
                : null,
          ),
        );
      }
    }
    print("llegamos aquqi6");

    // Parsear evidencias
    final evidencias = <EvidenciaOrden>[];
    if (json['evidencias'] != null) {
      for (final e in json['evidencias'] as List) {
        final ev = e as Map<String, dynamic>;
        evidencias.add(
          EvidenciaOrden(
            idEvidencia: ev['id_evidencia'] as int,
            tipo: ev['tipo'] as String?,
            url: ev['url'] as String?,
            descripcion: ev['descripcion'] as String?,
            fechaSubida: DateTime.parse(ev['fecha_subida'] as String),
          ),
        );
      }
    }
    print("llegamos aquqi78");

    // Parsear historial de estados
    final historial = <HistorialEstadoOrden>[];
    if (json['historico_estados'] != null) {
      var estado_anterior = null;
      for (final h in json['historico_estados'] as List) {
        final hist = h as Map<String, dynamic>;
        final usuario = hist['tecnico'] as Map<String, dynamic>?;
        historial.add(
          HistorialEstadoOrden(
            idHistorial: hist['id_historial'] as int,
            estadoAnterior: EstadoOrdenExtension.fromString(
              estado_anterior ?? '',
            ),
            estadoNuevo: EstadoOrdenExtension.fromString(
              hist['estado'] as String,
            ),
            comentario: hist['comentario'] as String?,
            fechaCambio: DateTime.parse(hist['fecha_cambio'] as String),
            usuarioNombre: usuario != null
                ? '${usuario['nombres'] ?? ''} ${usuario['apellidos'] ?? ''}'
                      .trim()
                : null,
          ),
        );
        estado_anterior = hist['estado'] as String;
      }
    }
    //agregamos un print para cada parametro del json que se supone que es String
    print("idOrden: ${json['id_orden']}");
    print("codigo: ${json['codigo']}");
    print("tipo: ${json['tipo']}");
    print("estado: ${json['estado']}");
    print("fechaCreacion: ${json['fecha_creacion']}");
    print("fechaAsignacion: ${json['fecha_asignacion']}");
    print("fechaLlegada: ${json['fecha_llegada']}");
    print("fechaInicioTrabajo: ${json['fecha_inicio_trabajo']}");
    print("fechaFinTrabajo: ${json['fecha_fin_trabajo']}");
    print("resultado: ${json['resultado']}");
    print("observacionesTecnico: ${json['observaciones_tecnico']}");
    print("notasCierre: ${json['notas_cierre']}");
    print("calificacionCliente: ${json['calificacion_cliente']}");

    return OrdenTrabajoDetailModel(
      idOrden: json['id_orden'] as int,
      codigo: json['codigo'] as String,
      tipo: TipoOrdenExtension.fromString(json['tipo'] as String),
      estado: EstadoOrdenExtension.fromString(json['estado'] as String),
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
      fechaAsignacion: json['fecha_asignacion'] != null
          ? DateTime.parse(json['fecha_asignacion'] as String)
          : null,
      fechaLlegada: json['fecha_llegada'] != null
          ? DateTime.parse(json['fecha_llegada'] as String)
          : null,
      fechaInicioTrabajo: json['fecha_inicio_trabajo'] != null
          ? DateTime.parse(json['fecha_inicio_trabajo'] as String)
          : null,
      fechaFinTrabajo: json['fecha_fin_trabajo'] != null
          ? DateTime.parse(json['fecha_fin_trabajo'] as String)
          : null,
      resultado: ResultadoOrdenExtension.fromString(
        json['resultado'] as String?,
      ),
      observacionesTecnico: json['observaciones_tecnico'] as String?,
      notasCierre: json['notas_cierre'] as String?,
      calificacionCliente: json['calificacion_cliente'] as int?,
      cliente: cliente,
      direccionServicio: direccion,
      tecnicoAsignado: tecnico,
      ticket: ticket,
      actividades: actividades,
      materiales: materiales,
      // evidencias: evidencias,
      historicoEstados: historial,
    );
  }
}
