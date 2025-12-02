# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

AFIS App is a Flutter mobile application for the AFIS ERP system (telecommunications/ISP operations). This is the mobile companion to the main Angular frontend and NestJS backend located in the parent `afis/` directory.

## Commands

```bash
# Install dependencies
flutter pub get

# Run the app (debug mode)
flutter run

# Run on specific device
flutter run -d <device_id>

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Analyze code for issues
flutter analyze

# Build for release
flutter build apk          # Android
flutter build ios          # iOS
flutter build web          # Web
```

## Architecture

### State Management
- **Riverpod** (`flutter_riverpod`) for state management
- App wrapped in `ProviderScope` at root (`main.dart`)
- Theme state managed via `StateProvider<ThemeMode>` in `core/theme/theme_provider.dart`

### Project Structure
```
lib/
├── main.dart              # App entry point, MaterialApp with Riverpod
├── login_screen.dart      # Login UI (currently without auth validation)
├── home_screen.dart       # Main screen with BottomNavigationBar
├── tabs/                  # Tab screens for bottom navigation
│   ├── inicio_tab.dart    # Home/Dashboard tab
│   ├── inventario_tab.dart # Inventory tab
│   ├── ordenes_tab.dart   # Work orders tab
│   └── perfil_tab.dart    # Profile tab (with theme toggle)
└── core/
    └── theme/
        ├── app_colors.dart    # Color constants (primary, backgrounds, etc.)
        ├── app_theme.dart     # Light/dark ThemeData definitions
        └── theme_provider.dart # Riverpod provider for theme mode
```

### Navigation Flow
1. `LoginScreen` → (tap login) → `HomeScreen`
2. `HomeScreen` uses `BottomNavigationBar` with 4 tabs: Inicio, Inventario, Ordenes, Perfil

### Theme System
- Material 3 enabled
- Light and dark themes defined in `AppTheme`
- Colors centralized in `AppColors`
- Theme toggle in `PerfilTab` using `themeModeProvider`

## Key Dependencies
- `flutter_riverpod: ^2.6.1` - State management
- `equatable: ^2.0.7` - Value equality
- `dartz: ^0.10.1` - Functional programming (Either, Option)

## SDK Requirements
- Dart SDK: `^3.10.0-290.4.beta`
- Flutter: Uses Material 3 design

## Relation to Main AFIS System
This app is intended to integrate with the AFIS backend (`afis-bk/`). See parent `afis/CLAUDE.md` for backend API documentation. Future development should implement authentication against the backend's JWT endpoints and consume the same API services.
