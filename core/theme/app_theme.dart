import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // 🎨 Paleta de colores principal
  static const _primaryColor = Color(0xFF1FCC1A); // Verde principal
  static const _secondaryColor = Color(0xFF00796B); // Verde azulado secundario
  static const _tertiaryColor = Color(0xFFFFC107); // Ámbar para acentos
  static const _errorColor = Color(0xFFD32F2F); // Rojo para errores
  static const _surfaceLightColor = Color(0xFFFFFFFF); // Blanco para superficie clara
  static const _onSurfaceColor = Color(0xFF212121); // Texto principal oscuro

  // ----------------------------------------------------------------
  // 🌞 TEMA CLARO (LIGHT THEME)
  // ----------------------------------------------------------------
  static ThemeData get lightTheme {
    final baseTheme = ThemeData.light(useMaterial3: true);

    return baseTheme.copyWith(
      // --- Esquema de colores ---
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        secondary: _secondaryColor,
        tertiary: _tertiaryColor,
        error: _errorColor,
        surface: _surfaceLightColor,
        onSurface: _onSurfaceColor,
        brightness: Brightness.light,
      ),

      // --- Tipografía con Google Fonts ---
      textTheme: _getTextTheme(baseTheme.textTheme, Brightness.light),

      // --- Estilos de componentes específicos ---
      appBarTheme: const AppBarTheme(
        elevation: 0.5,
        shadowColor: Colors.black26,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'GoogleSans',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: _onSurfaceColor,
        ),
      ),

      // CORRECCIÓN APLICADA AQUÍ
      cardTheme: baseTheme.cardTheme.copyWith(
        elevation: 1.5,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        surfaceTintColor: Colors.transparent, // Evita tinte de color en M3
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),

      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: _primaryColor, width: 2.0),
        ),
        labelStyle: const TextStyle(color: Colors.black54),
      ),
    );
  }

  // ----------------------------------------------------------------
  // 🌙 TEMA OSCURO (DARK THEME)
  // ----------------------------------------------------------------
  static ThemeData get darkTheme {
    final baseTheme = ThemeData.dark(useMaterial3: true);

    return baseTheme.copyWith(
      // --- Esquema de colores ---
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        secondary: _secondaryColor,
        tertiary: _tertiaryColor,
        error: _errorColor,
        brightness: Brightness.dark,
      ),

      // --- Tipografía con Google Fonts ---
      textTheme: _getTextTheme(baseTheme.textTheme, Brightness.dark),

      // --- Estilos de componentes específicos ---
      // CORRECCIÓN APLICADA AQUÍ
      cardTheme: baseTheme.cardTheme.copyWith(
        elevation: 1.5,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        surfaceTintColor: Colors.transparent, // Evita tinte de color en M3
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),

      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: _primaryColor, width: 2.0),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------
  // ✍️ FUNCIÓN HELPER PARA TIPOGRAFÍA
  // ----------------------------------------------------------------
  static TextTheme _getTextTheme(TextTheme baseTextTheme, Brightness brightness) {
    final textColor = brightness == Brightness.light ? _onSurfaceColor : Colors.white;
    final headlineColor = brightness == Brightness.light ? _primaryColor : _tertiaryColor;

    // Usando GoogleFonts para una tipografía más agradable
    return baseTextTheme.copyWith(
      displayLarge: GoogleFonts.roboto(fontSize: 57, fontWeight: FontWeight.w400, color: headlineColor),
      displayMedium: GoogleFonts.roboto(fontSize: 45, fontWeight: FontWeight.w400, color: headlineColor),
      displaySmall: GoogleFonts.roboto(fontSize: 36, fontWeight: FontWeight.w400, color: headlineColor),

      headlineLarge: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.w400, color: headlineColor),
      headlineMedium: GoogleFonts.roboto(fontSize: 28, fontWeight: FontWeight.w400, color: headlineColor),
      headlineSmall: GoogleFonts.roboto(fontSize: 24, fontWeight: FontWeight.w400, color: headlineColor),

      titleLarge: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.w500, color: textColor),
      titleMedium: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15, color: textColor),
      titleSmall: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1, color: textColor),

      bodyLarge: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5, color: textColor),
      bodyMedium: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25, color: textColor),
      bodySmall: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4, color: textColor),

      labelLarge: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 1.25, color: textColor),
      labelMedium: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.5, color: textColor),
      labelSmall: GoogleFonts.roboto(fontSize: 11, fontWeight: FontWeight.w400, letterSpacing: 0.5, color: textColor),
    ).apply(
      fontFamily: 'GoogleSans', // Una fuente de respaldo si GoogleFonts no carga
    );
  }
}