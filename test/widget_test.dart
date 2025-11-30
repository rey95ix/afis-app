import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:afis_app/main.dart';
import 'package:afis_app/theme_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App starts at Login Screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('Usuario'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
    expect(find.text('Iniciar Sesión'), findsOneWidget);
  });

  testWidgets('Login navigates to Home Screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Iniciar Sesión'));
    await tester.pumpAndSettle();

    expect(find.text('AFIS App'), findsOneWidget);
    expect(find.text('Pantalla de Inicio'), findsOneWidget);
  });

  testWidgets('Bottom Navigation switches tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    
    // Login first
    await tester.tap(find.text('Iniciar Sesión'));
    await tester.pumpAndSettle();

    // Check initial tab
    expect(find.text('Pantalla de Inicio'), findsOneWidget);

    // Tap Inventario
    await tester.tap(find.byIcon(Icons.inventory));
    await tester.pumpAndSettle();
    expect(find.text('Pantalla de Inventario'), findsOneWidget);

    // Tap Ordenes
    await tester.tap(find.byIcon(Icons.list_alt));
    await tester.pumpAndSettle();
    expect(find.text('Pantalla de Ordenes'), findsOneWidget);

    // Tap Perfil
    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();
    expect(find.text('Pantalla de Perfil'), findsOneWidget);
  });

  testWidgets('Theme switch toggles theme', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Login
    await tester.tap(find.text('Iniciar Sesión'));
    await tester.pumpAndSettle();

    // Go to Perfil
    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();

    // Check initial state (Light mode)
    // We can check the switch value
    expect(find.byType(Switch), findsOneWidget);
    Switch switchWidget = tester.widget(find.byType(Switch));
    expect(switchWidget.value, false);

    // Toggle switch
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // Check new state (Dark mode)
    switchWidget = tester.widget(find.byType(Switch));
    expect(switchWidget.value, true);
    
    // Verify theme mode in provider if possible, or check background color
    // But checking switch value confirms the logic was called.
  });
}
