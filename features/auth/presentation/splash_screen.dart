// ===============================================================
// ✨ SPLASH SCREEN – SST Management (Premium 2025)
// Autor: Victor Arroyo
// Descripción:
// Pantalla inicial que espera la inicialización de Firebase y
// redirige automáticamente al Login o al Home.
// ===============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    // 🕒 Simula pequeña espera para mostrar animación
    await Future.delayed(const Duration(seconds: 3));

    // 🔍 Comprueba si hay usuario autenticado
    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;
    if (user != null) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    const colorPrimario = Color(0xFF1A1E1A);
    const colorSecundario = Color(0xFF3C4A3D);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [colorPrimario, colorSecundario],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 👇 IMAGEN DEL LOGO INTEGRADA AQUÍ 👇
            Image.asset(
              'assets/images/logo_sst.png',
              height: 250, // Puedes ajustar el tamaño aquí
              width: 250,
            ).animate()
                .scale(duration: 1000.ms, curve: Curves.easeOutBack),

            const SizedBox(height: 20),
            Text(
              '',
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ).animate().fadeIn(duration: 900.ms),
            const SizedBox(height: 10),
            Text(
              '',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 14,
              ),
            ).animate().fadeIn(duration: 1200.ms),
            const SizedBox(height: 50),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ).animate().fadeIn(duration: 1400.ms),
          ],
        ),
      ),
    );
  }
}