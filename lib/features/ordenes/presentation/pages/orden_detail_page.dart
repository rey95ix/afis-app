import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/orden_trabajo.dart';
import '../../domain/entities/orden_trabajo_detail.dart';
import '../providers/orden_detail_provider.dart';

/// Pagina de detalle de una orden de trabajo
class OrdenDetailPage extends ConsumerStatefulWidget {
  final int idOrden;
  final VoidCallback onBack;

  const OrdenDetailPage({
    super.key,
    required this.idOrden,
    required this.onBack,
  });

  @override
  ConsumerState<OrdenDetailPage> createState() => _OrdenDetailPageState();
}

class _OrdenDetailPageState extends ConsumerState<OrdenDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ordenDetailProvider.notifier).loadOrdenDetail(widget.idOrden);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ordenDetailProvider);

    return Column(
      children: [
        // Header con boton volver
        _buildHeader(state.orden),
        // Contenido
        Expanded(
          child: _buildContent(state),
        ),
      ],
    );
  }

  Widget _buildHeader(OrdenTrabajoDetail? orden) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            IconButton(
              onPressed: widget.onBack,
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Volver',
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orden?.codigo ?? 'Cargando...',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (orden != null)
                    Row(
                      children: [
                        _TipoBadge(tipo: orden.tipo),
                        const SizedBox(width: 8),
                        _EstadoBadge(estado: orden.estado),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(OrdenDetailState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return _buildErrorState(state.error!);
    }

    if (state.orden == null) {
      return const Center(child: Text('No se encontro la orden'));
    }

    return Column(
      children: [
        // TabBar
        Container(
          color: Theme.of(context).cardColor,
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            tabs: [
              const Tab(text: 'General'),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Actividades'),
                    const SizedBox(width: 4),
                    _CountBadge(count: state.orden!.actividades.length),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Materiales'),
                    const SizedBox(width: 4),
                    _CountBadge(count: state.orden!.materiales.length),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Evidencias'),
                    const SizedBox(width: 4),
                    _CountBadge(count: state.orden!.evidencias.length),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Historial'),
                    const SizedBox(width: 4),
                    _CountBadge(count: state.orden!.historicoEstados.length),
                  ],
                ),
              ),
            ],
          ),
        ),
        // TabBarView
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _GeneralTab(orden: state.orden!),
              _ActividadesTab(actividades: state.orden!.actividades),
              _MaterialesTab(materiales: state.orden!.materiales),
              _EvidenciasTab(evidencias: state.orden!.evidencias),
              _HistorialTab(historial: state.orden!.historicoEstados),
            ],
          ),
        ),
      ],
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
              'Error al cargar la orden',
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
                    .read(ordenDetailProvider.notifier)
                    .loadOrdenDetail(widget.idOrden);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// TAB GENERAL
// ============================================================================

class _GeneralTab extends StatelessWidget {
  final OrdenTrabajoDetail orden;

  const _GeneralTab({required this.orden});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Informacion de la Orden
        _SectionCard(
          title: 'Informacion de la Orden',
          icon: Icons.assignment,
          children: [
            _InfoRow(label: 'Codigo', value: orden.codigo),
            _InfoRow(
              label: 'Tipo',
              child: _TipoBadge(tipo: orden.tipo),
            ),
            _InfoRow(
              label: 'Estado',
              child: _EstadoBadge(estado: orden.estado),
            ),
            _InfoRow(
              label: 'Fecha Creacion',
              value: _formatDateTime(orden.fechaCreacion),
            ),
            if (orden.fechaAsignacion != null)
              _InfoRow(
                label: 'Fecha Asignacion',
                value: _formatDateTime(orden.fechaAsignacion!),
              ),
            if (orden.fechaInicioTrabajo != null)
              _InfoRow(
                label: 'Inicio Trabajo',
                value: _formatDateTime(orden.fechaInicioTrabajo!),
              ),
            if (orden.fechaFinTrabajo != null)
              _InfoRow(
                label: 'Fin Trabajo',
                value: _formatDateTime(orden.fechaFinTrabajo!),
              ),
            if (orden.resultado != null)
              _InfoRow(
                label: 'Resultado',
                value: orden.resultado!.label,
              ),
          ],
        ),
        const SizedBox(height: 16),

        // Cliente
        if (orden.cliente != null)
          _SectionCard(
            title: 'Cliente',
            icon: Icons.person,
            children: [
              _InfoRow(
                label: 'Titular',
                value: orden.cliente!.titular ?? 'N/A',
              ),
              if (orden.cliente!.numeroContrato != null)
                _InfoRow(
                  label: 'Contrato',
                  value: orden.cliente!.numeroContrato!,
                ),
              if (orden.cliente!.telefono1 != null)
                _InfoRow(
                  label: 'Telefono',
                  value: orden.cliente!.telefono1!,
                  icon: Icons.phone,
                ),
              if (orden.cliente!.email != null)
                _InfoRow(
                  label: 'Email',
                  value: orden.cliente!.email!,
                  icon: Icons.email,
                ),
            ],
          ),
        if (orden.cliente != null) const SizedBox(height: 16),

        // Direccion
        if (orden.direccionServicio != null)
          _SectionCard(
            title: 'Direccion de Servicio',
            icon: Icons.location_on,
            children: [
              _InfoRow(
                label: 'Direccion',
                value: orden.direccionCompleta,
              ),
              if (orden.direccionServicio!.referencia != null)
                _InfoRow(
                  label: 'Referencia',
                  value: orden.direccionServicio!.referencia!,
                ),
            ],
          ),
        if (orden.direccionServicio != null) const SizedBox(height: 16),

        // Tecnico
        _SectionCard(
          title: 'Tecnico Asignado',
          icon: Icons.engineering,
          children: [
            _InfoRow(
              label: 'Nombre',
              value: orden.tecnicoNombreCompleto,
            ),
            if (orden.tecnicoAsignado?.telefono != null)
              _InfoRow(
                label: 'Telefono',
                value: orden.tecnicoAsignado!.telefono!,
                icon: Icons.phone,
              ),
            if (orden.tecnicoAsignado?.email != null)
              _InfoRow(
                label: 'Email',
                value: orden.tecnicoAsignado!.email!,
                icon: Icons.email,
              ),
          ],
        ),
        const SizedBox(height: 16),

        // Ticket (si existe)
        if (orden.ticket != null) ...[
          _SectionCard(
            title: 'Ticket de Origen',
            icon: Icons.confirmation_number,
            children: [
              _InfoRow(
                label: 'Codigo',
                value: orden.ticket!.codigo ?? '#${orden.ticket!.idTicket}',
              ),
              if (orden.ticket!.severidad != null)
                _InfoRow(
                  label: 'Severidad',
                  value: orden.ticket!.severidad!,
                ),
              if (orden.ticket!.descripcionProblema != null)
                _InfoRow(
                  label: 'Problema',
                  value: orden.ticket!.descripcionProblema!,
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        // Observaciones
        if (orden.observacionesTecnico != null)
          _SectionCard(
            title: 'Observaciones del Tecnico',
            icon: Icons.notes,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(orden.observacionesTecnico!),
              ),
            ],
          ),
        if (orden.observacionesTecnico != null) const SizedBox(height: 16),

        // Notas de cierre
        if (orden.notasCierre != null)
          _SectionCard(
            title: 'Notas de Cierre',
            icon: Icons.check_circle,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(orden.notasCierre!),
              ),
            ],
          ),
      ],
    );
  }

  String _formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
}

// ============================================================================
// TAB ACTIVIDADES
// ============================================================================

class _ActividadesTab extends StatelessWidget {
  final List<ActividadOrden> actividades;

  const _ActividadesTab({required this.actividades});

  @override
  Widget build(BuildContext context) {
    if (actividades.isEmpty) {
      return _EmptyState(
        icon: Icons.task_alt,
        message: 'No hay actividades registradas',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: actividades.length,
      itemBuilder: (context, index) {
        final actividad = actividades[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(
              actividad.completado
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: actividad.completado ? AppColors.success : Colors.grey,
            ),
            title: Text(actividad.descripcion),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (actividad.valorMedido != null)
                  Text(
                    'Valor: ${actividad.valorMedido}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(actividad.fechaCreacion),
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            isThreeLine: actividad.valorMedido != null,
          ),
        );
      },
    );
  }
}

// ============================================================================
// TAB MATERIALES
// ============================================================================

class _MaterialesTab extends StatelessWidget {
  final List<MaterialOrden> materiales;

  const _MaterialesTab({required this.materiales});

  @override
  Widget build(BuildContext context) {
    if (materiales.isEmpty) {
      return _EmptyState(
        icon: Icons.inventory_2,
        message: 'No hay materiales registrados',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: materiales.length,
      itemBuilder: (context, index) {
        final material = materiales[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                '${material.cantidad}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(material.nombre ?? 'Material'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (material.sku != null)
                  Text('SKU: ${material.sku}'),
                if (material.numeroSerie != null)
                  Text('Serie: ${material.numeroSerie}'),
                if (material.fechaUso != null)
                  Text(
                    DateFormat('dd/MM/yyyy').format(material.fechaUso!),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}

// ============================================================================
// TAB EVIDENCIAS
// ============================================================================

class _EvidenciasTab extends StatelessWidget {
  final List<EvidenciaOrden> evidencias;

  const _EvidenciasTab({required this.evidencias});

  @override
  Widget build(BuildContext context) {
    if (evidencias.isEmpty) {
      return _EmptyState(
        icon: Icons.photo_library,
        message: 'No hay evidencias registradas',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: evidencias.length,
      itemBuilder: (context, index) {
        final evidencia = evidencias[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              // TODO: Ver evidencia en pantalla completa
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: evidencia.esImagen && evidencia.url != null
                      ? Image.network(
                          evidencia.url!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _EvidenciaPlaceholder(
                            tipo: evidencia.tipo,
                          ),
                        )
                      : _EvidenciaPlaceholder(tipo: evidencia.tipo),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        evidencia.tipo ?? 'Archivo',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy').format(evidencia.fechaSubida),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EvidenciaPlaceholder extends StatelessWidget {
  final String? tipo;

  const _EvidenciaPlaceholder({this.tipo});

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.insert_drive_file;
    if (tipo != null) {
      if (tipo!.contains('pdf')) {
        icon = Icons.picture_as_pdf;
      } else if (tipo!.contains('video')) {
        icon = Icons.videocam;
      } else if (tipo!.contains('image')) {
        icon = Icons.image;
      }
    }

    return Container(
      color: Colors.grey[200],
      child: Icon(icon, size: 48, color: Colors.grey[400]),
    );
  }
}

// ============================================================================
// TAB HISTORIAL
// ============================================================================

class _HistorialTab extends StatelessWidget {
  final List<HistorialEstadoOrden> historial;

  const _HistorialTab({required this.historial});

  @override
  Widget build(BuildContext context) {
    if (historial.isEmpty) {
      return _EmptyState(
        icon: Icons.history,
        message: 'No hay historial de estados',
      );
    }

    // Ordenar por fecha descendente
    final sortedHistorial = List<HistorialEstadoOrden>.from(historial)
      ..sort((a, b) => b.fechaCambio.compareTo(a.fechaCambio));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedHistorial.length,
      itemBuilder: (context, index) {
        final item = sortedHistorial[index];
        final isLast = index == sortedHistorial.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline
              SizedBox(
                width: 40,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getEstadoColor(item.estadoNuevo),
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: Colors.grey[300],
                        ),
                      ),
                  ],
                ),
              ),
              // Contenido
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _EstadoBadge(estado: item.estadoNuevo),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm').format(item.fechaCambio),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                      if (item.usuarioNombre != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Por: ${item.usuarioNombre}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                      if (item.comentario != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.comentario!,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getEstadoColor(EstadoOrden estado) {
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

// ============================================================================
// WIDGETS COMPARTIDOS
// ============================================================================

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? child;
  final IconData? icon;

  const _InfoRow({
    required this.label,
    this.value,
    this.child,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          if (icon != null) ...[
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: child ??
                Text(
                  value ?? 'N/A',
                  style: const TextStyle(fontSize: 14),
                ),
          ),
        ],
      ),
    );
  }
}

class _TipoBadge extends StatelessWidget {
  final TipoOrden tipo;

  const _TipoBadge({required this.tipo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        tipo.label,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  final EstadoOrden estado;

  const _EstadoBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _getColor().withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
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

class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
