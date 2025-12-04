import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../domain/entities/salida_temporal_ot.dart';
import '../../domain/repositories/ordenes_ot_repository.dart';
import '../datasources/ordenes_ot_remote_datasource.dart';
import '../models/salida_temporal_ot_model.dart';

/// Implementacion del repositorio de Ordenes OT
class OrdenesOtRepositoryImpl implements OrdenesOtRepository {
  final OrdenesOtRemoteDataSource _remoteDataSource;

  OrdenesOtRepositoryImpl({OrdenesOtRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? OrdenesOtRemoteDataSourceImpl();

  @override
  Future<Either<String, PaginatedSalidas>> getSalidasTemporales(ListSalidasParams params) async {
    try {
      final result = await _remoteDataSource.getSalidasTemporales(params.toQueryParams());

      return Right(PaginatedSalidas(
        items: result['items'] as List<SalidaTemporalOtModel>,
        total: result['total'] as int,
        page: result['page'] as int,
        limit: result['limit'] as int,
        totalPages: result['totalPages'] as int,
      ));
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, SalidaTemporalOt>> getSalidaTemporalById(int id) async {
    try {
      final result = await _remoteDataSource.getSalidaTemporalById(id);
      return Right(result);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, SalidaTemporalOt>> createSalidaTemporal({
    required String codigo,
    required String fotoPath,
    required List<CreateDetalleDto> detalle,
    String? observaciones,
  }) async {
    try {
      final formData = FormData.fromMap({
        'codigo': codigo,
        if (observaciones != null && observaciones.isNotEmpty) 'observaciones': observaciones,
        'detalle': jsonEncode(detalle.map((d) => d.toJson()).toList()),
        'foto': await MultipartFile.fromFile(fotoPath, filename: 'formulario.jpg'),
      });

      final result = await _remoteDataSource.createSalidaTemporal(formData);
      return Right(result);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, SalidaTemporalOt>> cancelarSalidaTemporal(int id) async {
    try {
      final result = await _remoteDataSource.cancelarSalidaTemporal(id);
      return Right(result);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, List<SerieDisponible>>> getSeriesDisponibles(int idCatalogo) async {
    try {
      final result = await _remoteDataSource.getSeriesDisponibles(idCatalogo);
      return Right(result);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, StockDisponible>> getStockDisponible(int idCatalogo) async {
    try {
      final result = await _remoteDataSource.getStockDisponible(idCatalogo);
      return Right(result);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<Either<String, List<CatalogoProducto>>> getCatalogoProductos() async {
    try {
      final result = await _remoteDataSource.getCatalogoProductos();
      return Right(result);
    } catch (e) {
      return Left(e.toString().replaceAll('Exception: ', ''));
    }
  }
}
