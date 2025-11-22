// ===============================================================
// 🚀 MAIN – SST Management (Firebase + Riverpod + GoRouter)
// Autor: Victor Arroyo
// ===============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart'; // ✅ AGREGADO
import 'firebase_options.dart';
import 'app.dart';

Future<void> main() async {
  // 🔧 Necesario para inicializar plugins antes del runApp()
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ INICIALIZAR FORMATO DE FECHAS EN ESPAÑOL
  await initializeDateFormatting('es_ES', null);

  // 🔥 Inicialización segura de Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🧠 Iniciar Riverpod y lanzar la app
  runApp(
    const ProviderScope(
      child: SSTManagementApp(),
    ),
  );
}