import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/salida_temporal_ot.dart';
import '../providers/ordenes_ot_provider.dart';

/// Pagina de detalle de Salida Temporal OT
class OrdenesOtDetailPage extends ConsumerStatefulWidget {
  final int salidaId;
  final VoidCallback onBack;

  const OrdenesOtDetailPage({
    super.key,
    required this.salidaId,
    required this.onBack,
  });

  @override
  ConsumerState<OrdenesOtDetailPage> createState() => _OrdenesOtDetailPageState();
}

class _OrdenesOtDetailPageState extends ConsumerState<OrdenesOtDetailPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(salidaDetalleProvider.notifier).loadDetalle(widget.salidaId);
    });
  }

  Future<void> _cancelarSalida() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber, color: AppColors.warning, size: 48),
        title: const Text('Cancelar Salida'),
        content: const Text(
          'Esta seguro de cancelar esta salida? '
          'Los productos seran devueltos al inventario.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Si, Cancelar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await ref.read(salidaDetalleProvider.notifier).cancelarSalida(widget.salidaId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Salida cancelada exitosamente'),
            backgroundColor: AppColors.success,
          ),
        );
        ref.read(salidasTemporalesProvider.notifier).refresh();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(salidaDetalleProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: Text(state.salida != null ? 'OT: ${state.salida!.codigo}' : 'Detalle'),
        actions: [
          if (state.salida?.isProcesada == true)
            IconButton(
              icon: const Icon(Icons.cancel_outlined),
              onPressed: state.isLoading ? null : _cancelarSalida,
              tooltip: 'Cancelar Salida',
            ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? _buildError(state.error!)
              : state.salida != null
                  ? _buildContent(state.salida!)
                  : const SizedBox.shrink(),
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
            onPressed: () => ref.read(salidaDetalleProvider.notifier).loadDetalle(widget.salidaId),
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(SalidaTemporalOt salida) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con estado
          _buildHeaderCard(salida, dateFormat),
          const SizedBox(height: 16),

          // Informacion general
          _buildInfoCard(salida, dateFormat),
          const SizedBox(height: 16),

          // Observaciones
          if (salida.observaciones != null && salida.observaciones!.isNotEmpty)
            _buildObservacionesCard(salida.observaciones!),

          // Foto del formulario
          if (salida.urlFotoFormulario != null) ...[
            const SizedBox(height: 16),
            _buildFotoCard(salida.urlFotoFormulario!),
          ],

          // Productos
          const SizedBox(height: 16),
          _buildProductosCard(salida.detalle),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(SalidaTemporalOt salida, DateFormat dateFormat) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.assignment,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OT: ${salida.codigo}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateFormat.format(salida.fechaSalida),
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            _buildEstadoBadge(salida.estado),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(SalidaTemporalOt salida, DateFormat dateFormat) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informacion General',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.warehouse_outlined, 'Bodega', salida.bodegaOrigenNombre ?? '-'),
            _buildInfoRow(Icons.person_outline, 'Creado por', salida.usuarioCreaNombre ?? '-'),
            _buildInfoRow(Icons.calendar_today, 'Fecha creacion', dateFormat.format(salida.fechaCreacion)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text('$label: ', style: TextStyle(color: Colors.grey[600])),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildObservacionesCard(String observaciones) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.notes, size: 18),
                SizedBox(width: 8),
                Text('Observaciones', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text(observaciones),
          ],
        ),
      ),
    );
  }

  Widget _buildFotoCard(String url) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.photo_camera, size: 18),
                SizedBox(width: 8),
                Text('Foto del Formulario', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                url,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductosCard(List<SalidaTemporalOtDetalle> detalle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.inventory_2_outlined, size: 18),
                const SizedBox(width: 8),
                const Text('Productos', style: TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${detalle.length}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...detalle.map((item) => _buildProductoItem(item)),
          ],
        ),
      ),
    );
  }

  Widget _buildProductoItem(SalidaTemporalOtDetalle item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.catalogoNombre ?? 'Producto',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                'Cant: ${item.cantidad}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (item.catalogoCodigo != null) ...[
            const SizedBox(height: 2),
            Text(
              'Codigo: ${item.catalogoCodigo}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
          if (item.tieneSerie) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.qr_code, size: 14, color: AppColors.info),
                const SizedBox(width: 4),
                Text(
                  'Serie: ${item.numeroSerie ?? "-"}',
                  style: const TextStyle(fontSize: 12, color: AppColors.info),
                ),
                if (item.macAddress != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    'MAC: ${item.macAddress}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
          ],
          if (item.observaciones != null && item.observaciones!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.observaciones!,
              style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEstadoBadge(EstadoSalidaTemporal estado) {
    final isProcesada = estado == EstadoSalidaTemporal.procesada;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (isProcesada ? AppColors.success : AppColors.danger).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        isProcesada ? 'Procesada' : 'Cancelada',
        style: TextStyle(
          color: isProcesada ? AppColors.success : AppColors.danger,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
