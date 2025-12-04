import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../domain/entities/orden_trabajo.dart';
import '../../domain/entities/orden_trabajo_detail.dart';
import '../../domain/repositories/ordenes_repository.dart';
import '../datasources/ordenes_remote_datasource.dart';

/// Implementacion del repositorio de ordenes de trabajo
class OrdenesRepositoryImpl implements OrdenesRepository {
  final OrdenesRemoteDataSource _remoteDataSource;

  OrdenesRepositoryImpl({OrdenesRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? OrdenesRemoteDataSource();

  @override
  Future<Either<String, OrdenesResponse>> getOrdenes({
    required int idTecnico,
    int page = 1,
    int limit = 10,
    String? estado,
  }) async {
    try {
      final response = await _remoteDataSource.getOrdenes(
        idTecnico: idTecnico,
        page: page,
        limit: limit,
        estado: estado,
      );
      return Right(response.toEntity());
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left('Error inesperado: $e');
    }
  }

  @override
  Future<Either<String, OrdenTrabajo>> getOrdenById(int id) async {
    try {
      final response = await _remoteDataSource.getOrdenById(id);
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left('Error inesperado: $e');
    }
  }

  @override
  Future<Either<String, OrdenTrabajoDetail>> getOrdenDetail(int id) async {
    try {
      final response = await _remoteDataSource.getOrdenDetail(id);
      return Right(response);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left('Error inesperado: $e');
    }
  }

  String _handleDioError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;

      if (data is Map<String, dynamic> && data.containsKey('message')) {
        return data['message'] as String;
      }

      switch (statusCode) {
        case 401:
          return 'Sesion expirada. Por favor inicie sesion nuevamente.';
        case 403:
          return 'No tiene permisos para ver las ordenes de trabajo.';
        case 404:
          return 'Orden de trabajo no encontrada.';
        case 500:
          return 'Error del servidor. Intente mas tarde.';
        default:
          return 'Error de conexion ($statusCode)';
      }
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Tiempo de espera agotado. Verifique su conexion.';
    }

    if (e.type == DioExceptionType.connectionError) {
      return 'Sin conexion a internet.';
    }

    return 'Error de red: ${e.message}';
  }
}
