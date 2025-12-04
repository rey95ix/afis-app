import 'package:dartz/dartz.dart';
import '../entities/salida_temporal_ot.dart';

/// Parametros para listar salidas temporales
class ListSalidasParams {
  final int page;
  final int limit;
  final String? estado;
  final String? codigo;
  final DateTime? fechaDesde;
  final DateTime? fechaHasta;

  const ListSalidasParams({
    this.page = 1,
    this.limit = 10,
    this.estado,
    this.codigo,
    this.fechaDesde,
    this.fechaHasta,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (estado != null) params['estado'] = estado;
    if (codigo != null && codigo!.isNotEmpty) params['codigo'] = codigo;
    if (fechaDesde != null) params['fecha_desde'] = fechaDesde!.toIso8601String().split('T').first;
    if (fechaHasta != null) params['fecha_hasta'] = fechaHasta!.toIso8601String().split('T').first;
    return params;
  }
}

/// Respuesta paginada de salidas temporales
class PaginatedSalidas {
  final List<SalidaTemporalOt> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const PaginatedSalidas({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });
}

/// DTO para crear detalle de salida
class CreateDetalleDto {
  final int idCatalogo;
  final int cantidad;
  final int? idSerie;
  final String? observaciones;

  const CreateDetalleDto({
    required this.idCatalogo,
    required this.cantidad,
    this.idSerie,
    this.observaciones,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'id_catalogo': idCatalogo,
      'cantidad': cantidad,
    };
    if (idSerie != null) json['id_serie'] = idSerie;
    if (observaciones != null && observaciones!.isNotEmpty) {
      json['observaciones'] = observaciones;
    }
    return json;
  }
}

/// Interfaz del repositorio de Ordenes OT
abstract class OrdenesOtRepository {
  /// Obtener listado paginado de salidas temporales
  Future<Either<String, PaginatedSalidas>> getSalidasTemporales(ListSalidasParams params);

  /// Obtener detalle de una salida temporal
  Future<Either<String, SalidaTemporalOt>> getSalidaTemporalById(int id);

  /// Crear nueva salida temporal
  Future<Either<String, SalidaTemporalOt>> createSalidaTemporal({
    required String codigo,
    required String fotoPath,
    required List<CreateDetalleDto> detalle,
    String? observaciones,
  });

  /// Cancelar salida temporal
  Future<Either<String, SalidaTemporalOt>> cancelarSalidaTemporal(int id);

  /// Obtener series disponibles de un producto
  Future<Either<String, List<SerieDisponible>>> getSeriesDisponibles(int idCatalogo);

  /// Obtener stock disponible de un producto
  Future<Either<String, StockDisponible>> getStockDisponible(int idCatalogo);

  /// Obtener productos del catalogo
  Future<Either<String, List<CatalogoProducto>>> getCatalogoProductos();
}
