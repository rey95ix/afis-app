import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/ordenes_ot_repository_impl.dart';
import '../../domain/entities/salida_temporal_ot.dart';
import '../../domain/repositories/ordenes_ot_repository.dart';

/// Provider del repositorio
final ordenesOtRepositoryProvider = Provider<OrdenesOtRepository>((ref) {
  return OrdenesOtRepositoryImpl();
});

/// Estado del listado de salidas temporales
class SalidasTemporalesState {
  final List<SalidaTemporalOt> items;
  final bool isLoading;
  final String? error;
  final int currentPage;
  final int totalPages;
  final int total;
  final String? filtroEstado;
  final String? filtroCodigo;

  const SalidasTemporalesState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.currentPage = 1,
    this.totalPages = 1,
    this.total = 0,
    this.filtroEstado,
    this.filtroCodigo,
  });

  SalidasTemporalesState copyWith({
    List<SalidaTemporalOt>? items,
    bool? isLoading,
    String? error,
    int? currentPage,
    int? totalPages,
    int? total,
    String? filtroEstado,
    String? filtroCodigo,
  }) {
    return SalidasTemporalesState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      filtroEstado: filtroEstado ?? this.filtroEstado,
      filtroCodigo: filtroCodigo ?? this.filtroCodigo,
    );
  }
}

/// Notifier para el listado de salidas temporales
class SalidasTemporalesNotifier extends StateNotifier<SalidasTemporalesState> {
  final OrdenesOtRepository _repository;

  SalidasTemporalesNotifier(this._repository)
    : super(const SalidasTemporalesState());

  /// Cargar salidas temporales
  Future<void> loadSalidas({int page = 1}) async {
    state = state.copyWith(isLoading: true, error: null);

    final params = ListSalidasParams(
      page: page,
      estado: state.filtroEstado,
      codigo: state.filtroCodigo,
    );

    final result = await _repository.getSalidasTemporales(params);

    result.fold(
      (error) => state = state.copyWith(isLoading: false, error: error),
      (paginated) => state = state.copyWith(
        isLoading: false,
        items: paginated.items,
        currentPage: paginated.page,
        totalPages: paginated.totalPages,
        total: paginated.total,
      ),
    );
  }

  /// Aplicar filtros
  void setFiltros({String? estado, String? codigo}) {
    state = state.copyWith(filtroEstado: estado, filtroCodigo: codigo);
    loadSalidas();
  }

  /// Limpiar filtros
  void clearFiltros() {
    state = const SalidasTemporalesState();
    loadSalidas();
  }

  /// Refrescar lista
  Future<void> refresh() async {
    await loadSalidas(page: 1);
  }
}

/// Provider del estado de salidas temporales
final salidasTemporalesProvider =
    StateNotifierProvider<SalidasTemporalesNotifier, SalidasTemporalesState>((
      ref,
    ) {
      final repository = ref.watch(ordenesOtRepositoryProvider);
      return SalidasTemporalesNotifier(repository);
    });

/// Estado del detalle de salida
class SalidaDetalleState {
  final SalidaTemporalOt? salida;
  final bool isLoading;
  final String? error;

  const SalidaDetalleState({this.salida, this.isLoading = false, this.error});

  SalidaDetalleState copyWith({
    SalidaTemporalOt? salida,
    bool? isLoading,
    String? error,
  }) {
    return SalidaDetalleState(
      salida: salida ?? this.salida,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier para el detalle de salida
class SalidaDetalleNotifier extends StateNotifier<SalidaDetalleState> {
  final OrdenesOtRepository _repository;

  SalidaDetalleNotifier(this._repository) : super(const SalidaDetalleState());

  /// Cargar detalle
  Future<void> loadDetalle(int id) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getSalidaTemporalById(id);

    result.fold(
      (error) => state = state.copyWith(isLoading: false, error: error),
      (salida) => state = state.copyWith(isLoading: false, salida: salida),
    );
  }

  /// Cancelar salida
  Future<bool> cancelarSalida(int id) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.cancelarSalidaTemporal(id);

    return result.fold(
      (error) {
        state = state.copyWith(isLoading: false, error: error);
        return false;
      },
      (salida) {
        state = state.copyWith(isLoading: false, salida: salida);
        return true;
      },
    );
  }

  /// Limpiar estado
  void clear() {
    state = const SalidaDetalleState();
  }
}

/// Provider del detalle de salida
final salidaDetalleProvider =
    StateNotifierProvider<SalidaDetalleNotifier, SalidaDetalleState>((ref) {
      final repository = ref.watch(ordenesOtRepositoryProvider);
      return SalidaDetalleNotifier(repository);
    });

/// Estado para crear salida
class CreateSalidaState {
  final bool isLoading;
  final String? error;
  final List<CatalogoProducto> productos;
  final List<SerieDisponible> seriesDisponibles;
  final StockDisponible? stockDisponible;
  final bool isLoadingProductos;
  final bool isLoadingDisponibilidad;

  const CreateSalidaState({
    this.isLoading = false,
    this.error,
    this.productos = const [],
    this.seriesDisponibles = const [],
    this.stockDisponible,
    this.isLoadingProductos = false,
    this.isLoadingDisponibilidad = false,
  });

  CreateSalidaState copyWith({
    bool? isLoading,
    String? error,
    List<CatalogoProducto>? productos,
    List<SerieDisponible>? seriesDisponibles,
    StockDisponible? stockDisponible,
    bool? isLoadingProductos,
    bool? isLoadingDisponibilidad,
  }) {
    return CreateSalidaState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      productos: productos ?? this.productos,
      seriesDisponibles: seriesDisponibles ?? this.seriesDisponibles,
      stockDisponible: stockDisponible ?? this.stockDisponible,
      isLoadingProductos: isLoadingProductos ?? this.isLoadingProductos,
      isLoadingDisponibilidad:
          isLoadingDisponibilidad ?? this.isLoadingDisponibilidad,
    );
  }
}

/// Notifier para crear salida
class CreateSalidaNotifier extends StateNotifier<CreateSalidaState> {
  final OrdenesOtRepository _repository;

  CreateSalidaNotifier(this._repository) : super(const CreateSalidaState());

  /// Cargar productos del catalogo
  Future<void> loadProductos() async {
    state = state.copyWith(isLoadingProductos: true, error: null);

    final result = await _repository.getCatalogoProductos();

    result.fold(
      (error) =>
          state = state.copyWith(isLoadingProductos: false, error: error),
      (productos) => state = state.copyWith(
        isLoadingProductos: false,
        productos: productos,
      ),
    );
  }

  /// Cargar disponibilidad de un producto
  Future<void> loadDisponibilidad(int idCatalogo, bool usaSerie) async {
    state = state.copyWith(
      isLoadingDisponibilidad: true,
      error: null,
      seriesDisponibles: [],
      stockDisponible: null,
    );
    if (usaSerie) {
      final result = await _repository.getSeriesDisponibles(idCatalogo);
      result.fold(
        (error) => state = state.copyWith(
          isLoadingDisponibilidad: false,
          error: error,
        ),
        (series) => state = state.copyWith(
          isLoadingDisponibilidad: false,
          seriesDisponibles: series,
        ),
      );
    } else {
      final result = await _repository.getStockDisponible(idCatalogo);
      result.fold(
        (error) => state = state.copyWith(
          isLoadingDisponibilidad: false,
          error: error,
        ),
        (stock) => state = state.copyWith(
          isLoadingDisponibilidad: false,
          stockDisponible: stock,
        ),
      );
    }
  }

  /// Crear salida temporal
  Future<bool> createSalida({
    required String codigo,
    required String fotoPath,
    required List<CreateDetalleDto> detalle,
    String? observaciones,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.createSalidaTemporal(
      codigo: codigo,
      fotoPath: fotoPath,
      detalle: detalle,
      observaciones: observaciones,
    );

    return result.fold(
      (error) {
        state = state.copyWith(isLoading: false, error: error);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  /// Limpiar disponibilidad
  void clearDisponibilidad() {
    state = state.copyWith(seriesDisponibles: [], stockDisponible: null);
  }

  /// Limpiar estado
  void clear() {
    state = const CreateSalidaState();
  }
}

/// Provider para crear salida
final createSalidaProvider =
    StateNotifierProvider<CreateSalidaNotifier, CreateSalidaState>((ref) {
      final repository = ref.watch(ordenesOtRepositoryProvider);
      return CreateSalidaNotifier(repository);
    });
