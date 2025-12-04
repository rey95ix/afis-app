import 'package:equatable/equatable.dart';

/// Estado de una salida temporal
enum EstadoSalidaTemporal { procesada, cancelada }

/// Entidad de Salida Temporal OT
class SalidaTemporalOt extends Equatable {
  final int idSalidaTemporal;
  final String codigo;
  final EstadoSalidaTemporal estado;
  final int idBodegaOrigen;
  final int idUsuarioCrea;
  final String? urlFotoFormulario;
  final String? observaciones;
  final DateTime fechaSalida;
  final DateTime fechaCreacion;
  final DateTime? fechaUltimaActualizacion;
  final List<SalidaTemporalOtDetalle> detalle;
  final String? bodegaOrigenNombre;
  final String? usuarioCreaNombre;

  const SalidaTemporalOt({
    required this.idSalidaTemporal,
    required this.codigo,
    required this.estado,
    required this.idBodegaOrigen,
    required this.idUsuarioCrea,
    this.urlFotoFormulario,
    this.observaciones,
    required this.fechaSalida,
    required this.fechaCreacion,
    this.fechaUltimaActualizacion,
    this.detalle = const [],
    this.bodegaOrigenNombre,
    this.usuarioCreaNombre,
  });

  bool get isProcesada => estado == EstadoSalidaTemporal.procesada;
  bool get isCancelada => estado == EstadoSalidaTemporal.cancelada;

  @override
  List<Object?> get props => [
        idSalidaTemporal,
        codigo,
        estado,
        idBodegaOrigen,
        idUsuarioCrea,
        urlFotoFormulario,
        observaciones,
        fechaSalida,
        fechaCreacion,
        fechaUltimaActualizacion,
        detalle,
      ];
}

/// Detalle de una salida temporal
class SalidaTemporalOtDetalle extends Equatable {
  final int idDetalle;
  final int idCatalogo;
  final int cantidad;
  final int? idSerie;
  final String? observaciones;
  final String? catalogoNombre;
  final String? catalogoCodigo;
  final String? numeroSerie;
  final String? macAddress;

  const SalidaTemporalOtDetalle({
    required this.idDetalle,
    required this.idCatalogo,
    required this.cantidad,
    this.idSerie,
    this.observaciones,
    this.catalogoNombre,
    this.catalogoCodigo,
    this.numeroSerie,
    this.macAddress,
  });

  bool get tieneSerie => idSerie != null;

  @override
  List<Object?> get props => [
        idDetalle,
        idCatalogo,
        cantidad,
        idSerie,
        observaciones,
        catalogoNombre,
        catalogoCodigo,
        numeroSerie,
        macAddress,
      ];
}

/// Serie disponible para salida
class SerieDisponible extends Equatable {
  final int idSerie;
  final String numeroSerie;
  final String? macAddress;

  const SerieDisponible({
    required this.idSerie,
    required this.numeroSerie,
    this.macAddress,
  });

  @override
  List<Object?> get props => [idSerie, numeroSerie, macAddress];
}

/// Stock disponible de un producto
class StockDisponible extends Equatable {
  final int idCatalogo;
  final String nombre;
  final int cantidadDisponible;
  final bool usaSerie;

  const StockDisponible({
    required this.idCatalogo,
    required this.nombre,
    required this.cantidadDisponible,
    required this.usaSerie,
  });

  @override
  List<Object?> get props => [idCatalogo, nombre, cantidadDisponible, usaSerie];
}

/// Producto del catalogo
class CatalogoProducto extends Equatable {
  final int idCatalogo;
  final String nombre;
  final String? codigo;
  final bool usaSerie;

  const CatalogoProducto({
    required this.idCatalogo,
    required this.nombre,
    this.codigo,
    required this.usaSerie,
  });

  @override
  List<Object?> get props => [idCatalogo, nombre, codigo, usaSerie];
}
