// ===============================================================
// 🌗 THEME PROVIDER – SST Management (Persistente)
// Autor: Victor Arroyo
// Descripción:
// Control global del tema (claro/oscuro/sistema) con persistencia
// Compatible con Riverpod 3.x (NotifierProvider)
// ===============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ===============================================================
// 🧠 PROVIDER PRINCIPAL (Riverpod 3.x)
// ===============================================================
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

// ===============================================================
// 🌗 CONTROLADOR DEL TEMA (persistente con SharedPreferences)
// ===============================================================
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    _loadThemeMode(); // carga inicial
    return ThemeMode.system;
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);

    ThemeMode loadedMode;
    switch (value) {
      case 'light':
        loadedMode = ThemeMode.light;
        break;
      case 'dark':
        loadedMode = ThemeMode.dark;
        break;
      default:
        loadedMode = ThemeMode.system;
    }

    if (state != loadedMode) {
      state = loadedMode;
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    state = mode;

    switch (mode) {
      case ThemeMode.light:
        await prefs.setString(_key, 'light');
        break;
      case ThemeMode.dark:
        await prefs.setString(_key, 'dark');
        break;
      case ThemeMode.system:
        await prefs.setString(_key, 'system');
        break;
    }
  }
}
