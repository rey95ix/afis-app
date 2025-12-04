import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/salida_temporal_ot.dart';
import '../providers/ordenes_ot_provider.dart';

/// Pagina de listado de Salidas Temporales OT
class OrdenesOtListPage extends ConsumerStatefulWidget {
  final VoidCallback onCreatePressed;
  final Function(int id) onViewDetail;

  const OrdenesOtListPage({
    super.key,
    required this.onCreatePressed,
    required this.onViewDetail,
  });

  @override
  ConsumerState<OrdenesOtListPage> createState() => _OrdenesOtListPageState();
}

class _OrdenesOtListPageState extends ConsumerState<OrdenesOtListPage> {
  final _searchController = TextEditingController();
  String? _selectedEstado;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(salidasTemporalesProvider.notifier).loadSalidas();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _aplicarFiltros() {
    ref.read(salidasTemporalesProvider.notifier).setFiltros(
          estado: _selectedEstado,
          codigo: _searchController.text.isEmpty ? null : _searchController.text,
        );
  }

  void _limpiarFiltros() {
    _searchController.clear();
    setState(() => _selectedEstado = null);
    ref.read(salidasTemporalesProvider.notifier).clearFiltros();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(salidasTemporalesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Salidas OT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(salidasTemporalesProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros
          _buildFiltros(),

          // Lista
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? _buildError(state.error!)
                    : state.items.isEmpty
                        ? _buildEmpty()
                        : _buildList(state),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onCreatePressed,
        icon: const Icon(Icons.add),
        label: const Text('Nueva Salida'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildFiltros() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar por codigo OT',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _aplicarFiltros(),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String?>(
                icon: Badge(
                  isLabelVisible: _selectedEstado != null,
                  child: const Icon(Icons.filter_list),
                ),
                onSelected: (value) {
                  setState(() => _selectedEstado = value);
                  _aplicarFiltros();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: null, child: Text('Todos')),
                  const PopupMenuItem(value: 'PROCESADA', child: Text('Procesadas')),
                  const PopupMenuItem(value: 'CANCELADA', child: Text('Canceladas')),
                ],
              ),
            ],
          ),
          if (_selectedEstado != null || _searchController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Text(
                    'Filtros activos',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _limpiarFiltros,
                    child: const Text('Limpiar'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.danger),
          const SizedBox(height: 16),
          Text(error, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.read(salidasTemporalesProvider.notifier).refresh(),
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No hay salidas temporales',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Presiona el boton + para crear una nueva',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildList(SalidasTemporalesState state) {
    return RefreshIndicator(
      onRefresh: () => ref.read(salidasTemporalesProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: state.items.length,
        itemBuilder: (context, index) {
          final salida = state.items[index];
          return _SalidaCard(
            salida: salida,
            onTap: () => widget.onViewDetail(salida.idSalidaTemporal),
          );
        },
      ),
    );
  }
}

class _SalidaCard extends StatelessWidget {
  final SalidaTemporalOt salida;
  final VoidCallback onTap;

  const _SalidaCard({
    required this.salida,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'OT: ${salida.codigo}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          salida.bodegaOrigenNombre ?? 'Bodega',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildEstadoBadge(salida.estado),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person_outline, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    salida.usuarioCreaNombre ?? 'Usuario',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const Spacer(),
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    dateFormat.format(salida.fechaSalida),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              if (salida.detalle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${salida.detalle.length} producto(s)',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEstadoBadge(EstadoSalidaTemporal estado) {
    final isProcesada = estado == EstadoSalidaTemporal.procesada;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isProcesada ? AppColors.success : AppColors.danger).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isProcesada ? 'Procesada' : 'Cancelada',
        style: TextStyle(
          color: isProcesada ? AppColors.success : AppColors.danger,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
