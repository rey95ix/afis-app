import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/orden_trabajo.dart';
import '../providers/ordenes_provider.dart';

/// Pagina que muestra la lista de ordenes de trabajo
class OrdenesListPage extends ConsumerStatefulWidget {
  final int idTecnico;
  final void Function(int idOrden)? onOrdenTap;

  const OrdenesListPage({
    super.key,
    required this.idTecnico,
    this.onOrdenTap,
  });

  @override
  ConsumerState<OrdenesListPage> createState() => _OrdenesListPageState();
}

class _OrdenesListPageState extends ConsumerState<OrdenesListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ordenesProvider.notifier).loadOrdenes(widget.idTecnico);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(ordenesProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ordenesProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(ordenesProvider.notifier).refresh(),
      child: _buildContent(state),
    );
  }

  Widget _buildContent(OrdenesState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.ordenes.isEmpty) {
      return _buildErrorState(state.error!);
    }

    if (state.ordenes.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: state.ordenes.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.ordenes.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return _OrdenCard(
          orden: state.ordenes[index],
          onTap: widget.onOrdenTap,
        );
      },
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.danger),
            const SizedBox(height: 16),
            Text(
              'Error al cargar ordenes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref
                    .read(ordenesProvider.notifier)
                    .loadOrdenes(widget.idTecnico);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Sin ordenes asignadas',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'No tienes ordenes de trabajo asignadas por el momento.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card que muestra la informacion de una orden
class _OrdenCard extends StatelessWidget {
  final OrdenTrabajo orden;
  final void Function(int idOrden)? onTap;

  const _OrdenCard({required this.orden, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          onTap?.call(orden.idOrden);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Codigo + Badge Estado
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      orden.codigo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  _EstadoBadge(estado: orden.estado),
                ],
              ),
              const SizedBox(height: 12),

              // Cliente
              if (orden.clienteTitular != null)
                _InfoRow(
                  icon: Icons.person_outline,
                  text: orden.clienteTitular!,
                  iconColor: AppColors.primary,
                ),

              // Direccion
              if (orden.direccion != null || orden.municipio != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _InfoRow(
                    icon: Icons.location_on_outlined,
                    text: orden.direccionCompleta,
                    iconColor: AppColors.info,
                  ),
                ),

              // Tecnico
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _InfoRow(
                  icon: Icons.engineering_outlined,
                  text: orden.tecnicoNombreCompleto,
                  iconColor: AppColors.success,
                ),
              ),

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Footer: Tipo + Fecha
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TipoBadge(tipo: orden.tipo),
                  Text(
                    _formatDate(orden.fechaCreacion),
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}

/// Badge que muestra el estado de la orden con color
class _EstadoBadge extends StatelessWidget {
  final EstadoOrden estado;

  const _EstadoBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getColor().withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        estado.label,
        style: TextStyle(
          color: _getColor(),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getColor() {
    switch (estado) {
      case EstadoOrden.pendienteAsignacion:
        return AppColors.gray6Light;
      case EstadoOrden.asignada:
        return AppColors.info;
      case EstadoOrden.agendada:
        return AppColors.cyan;
      case EstadoOrden.enRuta:
        return AppColors.warning;
      case EstadoOrden.enProgreso:
        return AppColors.orange;
      case EstadoOrden.enEsperaCliente:
        return AppColors.purple;
      case EstadoOrden.reprogramada:
        return AppColors.pink;
      case EstadoOrden.completada:
        return AppColors.success;
      case EstadoOrden.cancelada:
        return AppColors.danger;
    }
  }
}

/// Badge que muestra el tipo de orden
class _TipoBadge extends StatelessWidget {
  final TipoOrden tipo;

  const _TipoBadge({required this.tipo});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_getIcon(), size: 16, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(
          tipo.label,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  IconData _getIcon() {
    switch (tipo) {
      case TipoOrden.incidencia:
        return Icons.warning_amber_outlined;
      case TipoOrden.instalacion:
        return Icons.add_circle_outline;
      case TipoOrden.mantenimiento:
        return Icons.build_outlined;
      case TipoOrden.reubicacion:
        return Icons.swap_horiz;
      case TipoOrden.retiro:
        return Icons.remove_circle_outline;
      case TipoOrden.mejora:
        return Icons.upgrade;
    }
  }
}

/// Fila de informacion con icono
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color iconColor;

  const _InfoRow({
    required this.icon,
    required this.text,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
