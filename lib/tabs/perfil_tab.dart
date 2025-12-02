import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/theme_provider.dart';
import '../features/auth/presentation/providers/auth_provider.dart';

/// Tab de perfil de usuario
class PerfilTab extends ConsumerWidget {
  const PerfilTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;
    final user = ref.watch(currentUserProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Avatar y nombre
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary,
            child: Text(
              _getInitials(user?.nombreCompleto ?? 'Usuario'),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Nombre completo
          Text(
            user?.nombreCompleto ?? 'Usuario',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),

          // Usuario/Email
          Text(
            user?.usuario ?? '',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 32),

          // Secciones
          _buildSection(
            context: context,
            title: 'Preferencias',
            children: [
              _buildSwitchTile(
                context: context,
                icon: Icons.dark_mode,
                title: 'Modo Oscuro',
                subtitle: 'Cambiar apariencia de la aplicacion',
                value: isDarkMode,
                onChanged: (value) {
                  ref.read(themeModeProvider.notifier).setTheme(
                    value ? ThemeMode.dark : ThemeMode.light,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildSection(
            context: context,
            title: 'Seguridad',
            children: [
              _buildListTile(
                context: context,
                icon: Icons.lock_outline,
                title: 'Cambiar Contrasena',
                subtitle: 'Actualiza tu contrasena de acceso',
                onTap: () => context.push('/change-password'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildSection(
            context: context,
            title: 'Sesion',
            children: [
              _buildListTile(
                context: context,
                icon: Icons.logout,
                title: 'Cerrar Sesion',
                subtitle: 'Salir de tu cuenta',
                iconColor: AppColors.danger,
                textColor: AppColors.danger,
                onTap: () => _showLogoutConfirmation(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Version de la app
          Text(
            'AFIS App v1.0.0',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].isNotEmpty ? parts[0][0].toUpperCase() : 'U';
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildListTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.primary),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right, color: textColor ?? Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.primary,
    );
  }

  void _showLogoutConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.logout, color: AppColors.danger, size: 48),
        title: const Text('Cerrar Sesion'),
        content: const Text(
          'Estas seguro que deseas cerrar tu sesion? '
          'Tendras que iniciar sesion nuevamente para acceder.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Cerrar Sesion'),
          ),
        ],
      ),
    );
  }
}
