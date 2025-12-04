import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/ordenes_repository_impl.dart';
import '../../domain/entities/orden_trabajo_detail.dart';
import '../../domain/repositories/ordenes_repository.dart';

/// Provider del repositorio de ordenes (reutilizado)
final ordenDetailRepositoryProvider = Provider<OrdenesRepository>((ref) {
  return OrdenesRepositoryImpl();
});

/// Estado del detalle de una orden
class OrdenDetailState {
  final OrdenTrabajoDetail? orden;
  final bool isLoading;
  final String? error;

  const OrdenDetailState({
    this.orden,
    this.isLoading = false,
    this.error,
  });

  OrdenDetailState copyWith({
    OrdenTrabajoDetail? orden,
    bool? isLoading,
    String? error,
  }) {
    return OrdenDetailState(
      orden: orden ?? this.orden,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier para manejar el estado del detalle de una orden
class OrdenDetailNotifier extends StateNotifier<OrdenDetailState> {
  final OrdenesRepository _repository;

  OrdenDetailNotifier(this._repository) : super(const OrdenDetailState());

  /// Carga el detalle de una orden
  Future<void> loadOrdenDetail(int idOrden) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getOrdenDetail(idOrden);

    result.fold(
      (error) => state = state.copyWith(
        isLoading: false,
        error: error,
        orden: null,
      ),
      (orden) => state = state.copyWith(
        isLoading: false,
        orden: orden,
      ),
    );
  }

  /// Limpia el estado
  void clear() {
    state = const OrdenDetailState();
  }
}

/// Provider principal del detalle de orden
final ordenDetailProvider =
    StateNotifierProvider<OrdenDetailNotifier, OrdenDetailState>((ref) {
  final repository = ref.watch(ordenDetailRepositoryProvider);
  return OrdenDetailNotifier(repository);
});
