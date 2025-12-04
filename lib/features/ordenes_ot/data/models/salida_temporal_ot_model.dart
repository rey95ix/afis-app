import '../../domain/entities/salida_temporal_ot.dart';

/// Modelo de Salida Temporal OT para serialización
class SalidaTemporalOtModel extends SalidaTemporalOt {
  const SalidaTemporalOtModel({
    required super.idSalidaTemporal,
    required super.codigo,
    required super.estado,
    required super.idBodegaOrigen,
    required super.idUsuarioCrea,
    super.urlFotoFormulario,
    super.observaciones,
    required super.fechaSalida,
    required super.fechaCreacion,
    super.fechaUltimaActualizacion,
    super.detalle,
    super.bodegaOrigenNombre,
    super.usuarioCreaNombre,
  });

  factory SalidaTemporalOtModel.fromJson(Map<String, dynamic> json) {
    final detalleList = json['detalle'] as List<dynamic>?;

    return SalidaTemporalOtModel(
      idSalidaTemporal: json['id_salida_temporal'] as int,
      codigo: json['codigo'] as String,
      estado: _parseEstado(json['estado'] as String),
      idBodegaOrigen: json['id_bodega_origen'] as int,
      idUsuarioCrea: json['id_usuario_crea'] as int,
      urlFotoFormulario: json['url_foto_formulario'] as String?,
      observaciones: json['observaciones'] as String?,
      fechaSalida: DateTime.parse(json['fecha_salida'] as String),
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
      fechaUltimaActualizacion: json['fecha_ultima_actualizacion'] != null
          ? DateTime.parse(json['fecha_ultima_actualizacion'] as String)
          : null,
      detalle: detalleList != null
          ? detalleList
              .map((e) => SalidaTemporalOtDetalleModel.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      bodegaOrigenNombre: json['bodega_origen']?['nombre'] as String?,
      usuarioCreaNombre: json['usuario_crea']?['nombres'] as String?,
    );
  }

  static EstadoSalidaTemporal _parseEstado(String estado) {
    switch (estado.toUpperCase()) {
      case 'PROCESADA':
        return EstadoSalidaTemporal.procesada;
      case 'CANCELADA':
        return EstadoSalidaTemporal.cancelada;
      default:
        return EstadoSalidaTemporal.procesada;
    }
  }
}

/// Modelo de detalle de salida temporal
class SalidaTemporalOtDetalleModel extends SalidaTemporalOtDetalle {
  const SalidaTemporalOtDetalleModel({
    required super.idDetalle,
    required super.idCatalogo,
    required super.cantidad,
    super.idSerie,
    super.observaciones,
    super.catalogoNombre,
    super.catalogoCodigo,
    super.numeroSerie,
    super.macAddress,
  });

  factory SalidaTemporalOtDetalleModel.fromJson(Map<String, dynamic> json) {
    final catalogo = json['catalogo'] as Map<String, dynamic>?;
    final serie = json['serie'] as Map<String, dynamic>?;

    return SalidaTemporalOtDetalleModel(
      idDetalle: json['id_detalle'] as int,
      idCatalogo: json['id_catalogo'] as int,
      cantidad: json['cantidad'] as int,
      idSerie: json['id_serie'] as int?,
      observaciones: json['observaciones'] as String?,
      catalogoNombre: catalogo?['nombre'] as String?,
      catalogoCodigo: catalogo?['codigo'] as String?,
      numeroSerie: serie?['numero_serie'] as String?,
      macAddress: serie?['mac_address'] as String?,
    );
  }
}

/// Modelo de serie disponible
class SerieDisponibleModel extends SerieDisponible {
  const SerieDisponibleModel({
    required super.idSerie,
    required super.numeroSerie,
    super.macAddress,
  });

  factory SerieDisponibleModel.fromJson(Map<String, dynamic> json) {
    return SerieDisponibleModel(
      idSerie: json['id_serie'] as int,
      numeroSerie: json['numero_serie'] as String,
      macAddress: json['mac_address'] as String?,
    );
  }
}

/// Modelo de stock disponible
class StockDisponibleModel extends StockDisponible {
  const StockDisponibleModel({
    required super.idCatalogo,
    required super.nombre,
    required super.cantidadDisponible,
    required super.usaSerie,
  });

  factory StockDisponibleModel.fromJson(Map<String, dynamic> json) {
    return StockDisponibleModel(
      idCatalogo: json['id_catalogo'] as int,
      nombre: json['nombre'] as String,
      cantidadDisponible: json['cantidad_disponible'] as int,
      usaSerie: json['usa_serie'] as bool? ?? false,
    );
  }
}

/// Modelo de producto del catalogo
class CatalogoProductoModel extends CatalogoProducto {
  const CatalogoProductoModel({
    required super.idCatalogo,
    required super.nombre,
    super.codigo,
    required super.usaSerie,
  });

  factory CatalogoProductoModel.fromJson(Map<String, dynamic> json) {
    return CatalogoProductoModel(
      idCatalogo: json['id_catalogo'] as int,
      nombre: json['nombre'] as String,
      codigo: json['codigo'] as String?,
      usaSerie: json['usa_serie'] as bool? ?? false,
    );
  }
}
