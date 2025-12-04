import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/salida_temporal_ot.dart';
import '../../domain/repositories/ordenes_ot_repository.dart';
import '../providers/ordenes_ot_provider.dart';

/// Item de producto agregado al formulario
class ProductoAgregado {
  final CatalogoProducto producto;
  final int cantidad;
  final SerieDisponible? serie;
  final String? observaciones;

  ProductoAgregado({
    required this.producto,
    required this.cantidad,
    this.serie,
    this.observaciones,
  });
}

/// Pagina para crear nueva Salida Temporal OT
class OrdenesOtCreatePage extends ConsumerStatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onCreated;

  const OrdenesOtCreatePage({
    super.key,
    required this.onBack,
    required this.onCreated,
  });

  @override
  ConsumerState<OrdenesOtCreatePage> createState() =>
      _OrdenesOtCreatePageState();
}

class _OrdenesOtCreatePageState extends ConsumerState<OrdenesOtCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _codigoController = TextEditingController();
  final _observacionesController = TextEditingController();
  final _cantidadController = TextEditingController();
  final _obsProductoController = TextEditingController();

  File? _fotoFormulario;
  CatalogoProducto? _productoSeleccionado;
  SerieDisponible? _serieSeleccionada;
  final List<ProductoAgregado> _productosAgregados = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(createSalidaProvider.notifier).loadProductos();
    });
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _observacionesController.dispose();
    _cantidadController.dispose();
    _obsProductoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFoto() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camara'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeria'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      final image = await picker.pickImage(source: source, imageQuality: 80);
      if (image != null) {
        setState(() => _fotoFormulario = File(image.path));
      }
    }
  }

  void _onProductoChanged(CatalogoProducto? producto) {
    setState(() {
      _productoSeleccionado = producto;
      _serieSeleccionada = null;
      _cantidadController.clear();
    });

    if (producto != null) {
      ref
          .read(createSalidaProvider.notifier)
          .loadDisponibilidad(producto.idCatalogo, producto.usaSerie);
    } else {
      ref.read(createSalidaProvider.notifier).clearDisponibilidad();
    }
  }

  void _agregarProducto() {
    if (_productoSeleccionado == null) return;

    final cantidad = int.tryParse(_cantidadController.text) ?? 1;

    if (_productoSeleccionado!.usaSerie && _serieSeleccionada == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Selecciona una serie')));
      return;
    }

    // Verificar que la serie no este ya agregada
    if (_serieSeleccionada != null) {
      final yaAgregada = _productosAgregados.any(
        (p) => p.serie?.idSerie == _serieSeleccionada!.idSerie,
      );
      if (yaAgregada) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Esta serie ya fue agregada')),
        );
        return;
      }
    }

    setState(() {
      _productosAgregados.add(
        ProductoAgregado(
          producto: _productoSeleccionado!,
          cantidad: _productoSeleccionado!.usaSerie ? 1 : cantidad,
          serie: _serieSeleccionada,
          observaciones: _obsProductoController.text.isNotEmpty
              ? _obsProductoController.text
              : null,
        ),
      );
      _productoSeleccionado = null;
      _serieSeleccionada = null;
      _cantidadController.clear();
      _obsProductoController.clear();
    });

    ref.read(createSalidaProvider.notifier).clearDisponibilidad();
  }

  void _removerProducto(int index) {
    setState(() => _productosAgregados.removeAt(index));
  }

  Future<void> _crearSalida() async {
    if (!_formKey.currentState!.validate()) return;

    if (_fotoFormulario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes agregar una foto del formulario')),
      );
      return;
    }

    if (_productosAgregados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes agregar al menos un producto')),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: AppColors.success,
          size: 48,
        ),
        title: const Text('Confirmar'),
        content: Text(
          'Se creara una salida temporal para OT ${_codigoController.text} '
          'con ${_productosAgregados.length} producto(s).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Crear'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final detalle = _productosAgregados
        .map(
          (p) => CreateDetalleDto(
            idCatalogo: p.producto.idCatalogo,
            cantidad: p.cantidad,
            idSerie: p.serie?.idSerie,
            observaciones: p.observaciones,
          ),
        )
        .toList();

    final success = await ref
        .read(createSalidaProvider.notifier)
        .createSalida(
          codigo: _codigoController.text,
          fotoPath: _fotoFormulario!.path,
          detalle: detalle,
          observaciones: _observacionesController.text.isNotEmpty
              ? _observacionesController.text
              : null,
        );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Salida creada exitosamente'),
          backgroundColor: AppColors.success,
        ),
      );
      ref.read(salidasTemporalesProvider.notifier).refresh();
      widget.onCreated();
    }
  }

  @override
  Widget build(BuildContext context) {
    final createState = ref.watch(createSalidaProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: const Text('Nueva Salida OT'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Codigo OT
            _buildSection('Informacion de la OT', [
              TextFormField(
                controller: _codigoController,
                decoration: const InputDecoration(
                  labelText: 'Codigo OT *',
                  hintText: 'Ej: OT-2024-001',
                  prefixIcon: Icon(Icons.assignment),
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El codigo OT es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _observacionesController,
                decoration: const InputDecoration(
                  labelText: 'Observaciones generales',
                  hintText: 'Opcional',
                  prefixIcon: Icon(Icons.notes),
                ),
                maxLines: 2,
              ),
            ]),
            const SizedBox(height: 16),

            // Foto del formulario
            _buildSection('Foto del Formulario', [
              InkWell(
                onTap: _seleccionarFoto,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _fotoFormulario == null
                          ? Colors.grey
                          : AppColors.primary,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: _fotoFormulario != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _fotoFormulario!,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                                onPressed: () =>
                                    setState(() => _fotoFormulario = null),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo,
                              size: 48,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Toca para agregar foto *',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                ),
              ),
            ]),
            const SizedBox(height: 16),

            // Agregar productos
            _buildSection('Agregar Productos', [
              // Selector de producto
              DropdownButtonFormField<CatalogoProducto>(
                initialValue: _productoSeleccionado,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Producto',
                  prefixIcon: Icon(Icons.inventory),
                ),
                items: createState.productos
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.nombre, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: createState.isLoadingProductos
                    ? null
                    : _onProductoChanged,
              ),

              if (_productoSeleccionado != null) ...[
                const SizedBox(height: 12),

                // Serie o cantidad segun tipo
                if (_productoSeleccionado!.usaSerie) ...[
                  if (createState.isLoadingDisponibilidad)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (createState.seriesDisponibles.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.warning, color: AppColors.warning),
                          SizedBox(width: 8),
                          Text('No hay series disponibles'),
                        ],
                      ),
                    )
                  else
                    DropdownButtonFormField<SerieDisponible>(
                      initialValue: _serieSeleccionada,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Serie *',
                        prefixIcon: Icon(Icons.qr_code),
                      ),
                      items: createState.seriesDisponibles
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                '${s.numeroSerie}${s.macAddress != null ? " (${s.macAddress})" : ""}',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (s) => setState(() => _serieSeleccionada = s),
                    ),
                ] else ...[
                  if (createState.isLoadingDisponibilidad)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else ...[
                    TextFormField(
                      controller: _cantidadController,
                      decoration: InputDecoration(
                        labelText: 'Cantidad *',
                        prefixIcon: const Icon(Icons.numbers),
                        helperText: createState.stockDisponible != null
                            ? 'Disponible: ${createState.stockDisponible!.cantidadDisponible}'
                            : null,
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _obsProductoController,
                  decoration: const InputDecoration(
                    labelText: 'Observacion del producto',
                    hintText: 'Opcional',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _agregarProducto,
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar Producto'),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 16),

            // Lista de productos agregados
            if (_productosAgregados.isNotEmpty)
              _buildSection(
                'Productos Agregados (${_productosAgregados.length})',
                _productosAgregados
                    .asMap()
                    .entries
                    .map(
                      (entry) => _buildProductoAgregadoItem(
                        entry.value,
                        () => _removerProducto(entry.key),
                      ),
                    )
                    .toList(),
              ),

            const SizedBox(height: 24),

            // Boton crear
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: createState.isLoading ? null : _crearSalida,
                icon: createState.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  createState.isLoading ? 'Guardando...' : 'Crear Salida',
                ),
              ),
            ),

            if (createState.error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: AppColors.danger),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        createState.error!,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildProductoAgregadoItem(
    ProductoAgregado item,
    VoidCallback onRemove,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.producto.nombre,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  item.serie != null
                      ? 'Serie: ${item.serie!.numeroSerie}'
                      : 'Cantidad: ${item.cantidad}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.danger),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
