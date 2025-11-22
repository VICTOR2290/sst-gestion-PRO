// ===============================================================
// 🌍 APP ROOT – SST Management (Premium 2025)
// Autor: Victor Arroyo
// Descripción:
// Punto central de configuración de tema, navegación y estado global.
// Usa GoRouter + Riverpod + Soporte para modo claro/oscuro dinámico.
// ===============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sst_management/core/routes/app_router.dart';
import 'package:sst_management/core/providers/theme_provider.dart';

class SSTManagementApp extends ConsumerWidget {
  const SSTManagementApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🔄 Escucha cambios en el modo de tema (claro / oscuro / sistema)
    final themeMode = ref.watch(themeModeProvider);

    // 🎨 Definición base de temas corporativos (modo claro / oscuro)
    final lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50)),
      scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
    );

    final darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4CAF50),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF121212),
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );

    // 🧭 Configuración principal del MaterialApp
    return MaterialApp.router(
      title: 'SST Management',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: lightTheme,
      darkTheme: darkTheme,
      routerConfig: appRouter,
    );

  }
}
