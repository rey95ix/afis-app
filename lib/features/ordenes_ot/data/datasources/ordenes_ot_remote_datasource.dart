import 'package:dio/dio.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/network/dio_client.dart';
import '../models/salida_temporal_ot_model.dart';

/// Datasource remoto para Ordenes OT
abstract class OrdenesOtRemoteDataSource {
  Future<Map<String, dynamic>> getSalidasTemporales(
    Map<String, dynamic> params,
  );
  Future<SalidaTemporalOtModel> getSalidaTemporalById(int id);
  Future<SalidaTemporalOtModel> createSalidaTemporal(FormData formData);
  Future<SalidaTemporalOtModel> cancelarSalidaTemporal(int id);
  Future<List<SerieDisponibleModel>> getSeriesDisponibles(int idCatalogo);
  Future<StockDisponibleModel> getStockDisponible(int idCatalogo);
  Future<List<CatalogoProductoModel>> getCatalogoProductos();
}

class OrdenesOtRemoteDataSourceImpl implements OrdenesOtRemoteDataSource {
  final Dio _dio = DioClient.instance;

  @override
  Future<Map<String, dynamic>> getSalidasTemporales(
    Map<String, dynamic> params,
  ) async {
    try {
      final response = await _dio.get(
        ApiConfig.salidasTemporalesOt,
        queryParameters: params,
      );

      final data = response.data;
      // print("Salidas Temporales OT Data:");
      // print(data);
      final items = (data['data']['data'] as List<dynamic>)
          .map((e) => SalidaTemporalOtModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return {
        'items': items,
        'total': data['total'] ?? items.length,
        'page': data['page'] ?? params['page'] ?? 1,
        'limit': data['limit'] ?? params['limit'] ?? 10,
        'totalPages': data['totalPages'] ?? 1,
      };
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<SalidaTemporalOtModel> getSalidaTemporalById(int id) async {
    try {
      final response = await _dio.get(ApiConfig.salidaTemporalOtById(id));
      return SalidaTemporalOtModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<SalidaTemporalOtModel> createSalidaTemporal(FormData formData) async {
    try {
      final response = await _dio.post(
        ApiConfig.salidasTemporalesOt,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return SalidaTemporalOtModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<SalidaTemporalOtModel> cancelarSalidaTemporal(int id) async {
    try {
      final response = await _dio.post(ApiConfig.cancelarSalidaTemporalOt(id));
      return SalidaTemporalOtModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<List<SerieDisponibleModel>> getSeriesDisponibles(
    int idCatalogo,
  ) async {
    try {
      final response = await _dio.get(ApiConfig.seriesDisponibles(idCatalogo));
      final data = response.data['data'] as List<dynamic>;
      return data
          .map((e) => SerieDisponibleModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<StockDisponibleModel> getStockDisponible(int idCatalogo) async {
    try {
      final response = await _dio.get(ApiConfig.stockDisponible(idCatalogo));
      return StockDisponibleModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<List<CatalogoProductoModel>> getCatalogoProductos() async {
    try {
      final response = await _dio.get(
        ApiConfig.catalogo,
        queryParameters: {'limit': 1000},
      );
      // Endpoint paginado: { data: { data: [...], meta: {...} } }
      final data = response.data['data']['data'] as List<dynamic>;
      return data
          .map((e) => CatalogoProductoModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final message = data['message'] ?? data['msg'] ?? 'Error desconocido';
        return Exception(message);
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Tiempo de conexion agotado');
      case DioExceptionType.connectionError:
        return Exception('Error de conexion. Verifica tu internet.');
      default:
        return Exception('Error de red: ${e.message}');
    }
  }
}
