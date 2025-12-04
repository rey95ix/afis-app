import 'package:flutter/material.dart';
import '../features/ordenes_ot/presentation/pages/ordenes_ot_create_page.dart';
import '../features/ordenes_ot/presentation/pages/ordenes_ot_detail_page.dart';
import '../features/ordenes_ot/presentation/pages/ordenes_ot_list_page.dart';

/// Tab de Ordenes OT (Salidas Temporales)
class OrdenesOtTab extends StatefulWidget {
  const OrdenesOtTab({super.key});

  @override
  State<OrdenesOtTab> createState() => _OrdenesOtTabState();
}

class _OrdenesOtTabState extends State<OrdenesOtTab> {
  /// Vista actual: 'list', 'create', 'detail'
  String _currentView = 'list';

  /// ID de la salida seleccionada para ver detalle
  int? _selectedSalidaId;

  void _goToList() {
    setState(() {
      _currentView = 'list';
      _selectedSalidaId = null;
    });
  }

  void _goToCreate() {
    setState(() {
      _currentView = 'create';
    });
  }

  void _goToDetail(int id) {
    setState(() {
      _currentView = 'detail';
      _selectedSalidaId = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentView) {
      case 'create':
        return OrdenesOtCreatePage(
          onBack: _goToList,
          onCreated: _goToList,
        );
      case 'detail':
        if (_selectedSalidaId != null) {
          return OrdenesOtDetailPage(
            salidaId: _selectedSalidaId!,
            onBack: _goToList,
          );
        }
        return OrdenesOtListPage(
          onCreatePressed: _goToCreate,
          onViewDetail: _goToDetail,
        );
      case 'list':
      default:
        return OrdenesOtListPage(
          onCreatePressed: _goToCreate,
          onViewDetail: _goToDetail,
        );
    }
  }
}
