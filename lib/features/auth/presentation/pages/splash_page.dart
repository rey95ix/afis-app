import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Pagina de splash que se muestra mientras se verifica la sesion
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo o icono de la app
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            // Nombre de la app
            Text(
              'AFIS',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              'Sistema de Gestion',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 48),

            // Indicador de carga
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
