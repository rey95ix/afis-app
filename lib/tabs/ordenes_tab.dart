import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/ordenes/presentation/pages/orden_detail_page.dart';
import '../features/ordenes/presentation/pages/ordenes_list_page.dart';

/// Tab de Ordenes de Trabajo
class OrdenesTab extends ConsumerStatefulWidget {
  const OrdenesTab({super.key});

  @override
  ConsumerState<OrdenesTab> createState() => _OrdenesTabState();
}

class _OrdenesTabState extends ConsumerState<OrdenesTab> {
  String _currentView = 'list';
  int? _selectedOrdenId;

  void _goToDetail(int idOrden) {
    setState(() {
      _currentView = 'detail';
      _selectedOrdenId = idOrden;
    });
  }

  void _goToList() {
    setState(() {
      _currentView = 'list';
      _selectedOrdenId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    // Si no hay usuario logueado, mostrar mensaje
    if (user == null) {
      return _buildNoUserState(context);
    }

    switch (_currentView) {
      case 'detail':
        if (_selectedOrdenId != null) {
          return OrdenDetailPage(
            idOrden: _selectedOrdenId!,
            onBack: _goToList,
          );
        }
        return OrdenesListPage(
          idTecnico: user.idUsuario,
          onOrdenTap: _goToDetail,
        );
      case 'list':
      default:
        return OrdenesListPage(
          idTecnico: user.idUsuario,
          onOrdenTap: _goToDetail,
        );
    }
  }

  Widget _buildNoUserState(BuildContext context) {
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
                color: AppColors.warning.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_off_outlined,
                size: 64,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Sesion no disponible',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Por favor inicia sesion para ver tus ordenes de trabajo.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
