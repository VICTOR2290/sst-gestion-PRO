// ===============================================================
// 🧱 BASE SCREEN – SST Management (Premium Edition 2025)
// Autor: Victor Arroyo
// Descripción:
// Plantilla base para todas las pantallas de la app SST Management.
// Incluye: AppBar coherente, flecha con animación, fondo adaptativo
// y compatibilidad con tema claro/oscuro.
// ===============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class BaseScreen extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final bool showBackButton;

  const BaseScreen({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: showBackButton
            ? IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          color: isDark ? Colors.white : Colors.black87,
          tooltip: "Volver",
          onPressed: () {
            if (context.canPop()) {
              context.pop(); // retroceso normal
            } else {
              // Animación tipo "slide right" hacia Home
              Navigator.of(context).push(_slideTo(const _HomeRedirect()));
            }
          },
        )
            : null,
        title: Text(
          title,
          style: GoogleFonts.montserrat(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: actions,
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }

  // ===============================================================
  // 🎞️ ANIMACIÓN "Slide Right" para volver al Home
  // ===============================================================
  PageRouteBuilder _slideTo(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        const begin = Offset(-1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        final tween =
        Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 450),
    );
  }
}

// ===============================================================
// 🏠 WIDGET INTERMEDIO DE RETORNO AL HOME (animado)
// ===============================================================
class _HomeRedirect extends StatelessWidget {
  const _HomeRedirect();

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(milliseconds: 100), () {
      context.go('/home');
    });
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
