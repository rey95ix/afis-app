import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/ordenes_repository_impl.dart';
import '../../domain/entities/orden_trabajo.dart';
import '../../domain/repositories/ordenes_repository.dart';

/// Provider del repositorio de ordenes
final ordenesRepositoryProvider = Provider<OrdenesRepository>((ref) {
  return OrdenesRepositoryImpl();
});

/// Estado de la lista de ordenes
class OrdenesState {
  final List<OrdenTrabajo> ordenes;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;
  final bool hasMore;
  final int? idTecnico;

  const OrdenesState({
    this.ordenes = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
    this.hasMore = true,
    this.idTecnico,
  });

  OrdenesState copyWith({
    List<OrdenTrabajo>? ordenes,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    int? currentPage,
    bool? hasMore,
    int? idTecnico,
  }) {
    return OrdenesState(
      ordenes: ordenes ?? this.ordenes,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      idTecnico: idTecnico ?? this.idTecnico,
    );
  }
}

/// Notifier para manejar el estado de ordenes
class OrdenesNotifier extends StateNotifier<OrdenesState> {
  final OrdenesRepository _repository;
  static const int _pageSize = 10;

  OrdenesNotifier(this._repository) : super(const OrdenesState());

  /// Carga las ordenes desde el inicio
  Future<void> loadOrdenes(int idTecnico) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      idTecnico: idTecnico,
      currentPage: 1,
    );

    final result = await _repository.getOrdenes(
      idTecnico: idTecnico,
      page: 1,
      limit: _pageSize,
    );

    result.fold(
      (error) => state = state.copyWith(
        isLoading: false,
        error: error,
        ordenes: [],
        hasMore: false,
      ),
      (response) => state = state.copyWith(
        isLoading: false,
        ordenes: response.ordenes,
        currentPage: response.page,
        hasMore: response.hasMore,
      ),
    );
  }

  /// Carga mas ordenes (paginacion infinita)
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.idTecnico == null) {
      return;
    }

    state = state.copyWith(isLoadingMore: true);

    final nextPage = state.currentPage + 1;
    final result = await _repository.getOrdenes(
      idTecnico: state.idTecnico!,
      page: nextPage,
      limit: _pageSize,
    );

    result.fold(
      (error) => state = state.copyWith(
        isLoadingMore: false,
        error: error,
      ),
      (response) => state = state.copyWith(
        isLoadingMore: false,
        ordenes: [...state.ordenes, ...response.ordenes],
        currentPage: response.page,
        hasMore: response.hasMore,
      ),
    );
  }

  /// Refresca las ordenes desde el inicio
  Future<void> refresh() async {
    if (state.idTecnico != null) {
      await loadOrdenes(state.idTecnico!);
    }
  }
}

/// Provider principal de ordenes
final ordenesProvider =
    StateNotifierProvider<OrdenesNotifier, OrdenesState>((ref) {
  final repository = ref.watch(ordenesRepositoryProvider);
  return OrdenesNotifier(repository);
});
