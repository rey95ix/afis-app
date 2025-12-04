import 'package:dio/dio.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/network/dio_client.dart';
import '../models/orden_trabajo_detail_model.dart';
import '../models/orden_trabajo_model.dart';

/// DataSource remoto para ordenes de trabajo
class OrdenesRemoteDataSource {
  final Dio _dio = DioClient.instance;

  /// Obtiene las ordenes de trabajo paginadas
  ///
  /// [idTecnico] - ID del tecnico para filtrar ordenes
  /// [page] - Numero de pagina (default: 1)
  /// [limit] - Cantidad de registros por pagina (default: 10)
  /// [estado] - Filtro opcional por estado
  Future<OrdenesResponseModel> getOrdenes({
    required int idTecnico,
    int page = 1,
    int limit = 10,
    String? estado,
  }) async {
    final queryParams = <String, dynamic>{
      'id_tecnico': idTecnico,
      'page': page,
      'limit': limit,
    };

    if (estado != null) {
      queryParams['estado'] = estado;
    }

    final response = await _dio.get(
      ApiConfig.ordenesTrabajo,
      queryParameters: queryParams,
    );
    return OrdenesResponseModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  /// Obtiene una orden de trabajo por ID (version simple)
  Future<OrdenTrabajoModel> getOrdenById(int id) async {
    final response = await _dio.get(ApiConfig.ordenTrabajoById(id));
    return OrdenTrabajoModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Obtiene el detalle completo de una orden de trabajo
  Future<OrdenTrabajoDetailModel> getOrdenDetail(int id) async {
    final response = await _dio.get(ApiConfig.ordenTrabajoById(id));
    return OrdenTrabajoDetailModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }
}
