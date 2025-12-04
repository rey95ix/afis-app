import 'package:dartz/dartz.dart';
import '../entities/orden_trabajo.dart';
import '../entities/orden_trabajo_detail.dart';

/// Interfaz del repositorio de ordenes de trabajo
abstract class OrdenesRepository {
  /// Obtiene las ordenes de trabajo paginadas para un tecnico
  Future<Either<String, OrdenesResponse>> getOrdenes({
    required int idTecnico,
    int page = 1,
    int limit = 10,
    String? estado,
  });

  /// Obtiene una orden de trabajo por ID
  Future<Either<String, OrdenTrabajo>> getOrdenById(int id);

  /// Obtiene el detalle completo de una orden de trabajo
  Future<Either<String, OrdenTrabajoDetail>> getOrdenDetail(int id);
}
