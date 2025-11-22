import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sst_management/features/auth/presentation/login_screen.dart';
import 'package:sst_management/features/contratistas/presentation/contratista_list_view.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Escucha los cambios en el estado de autenticación de Firebase en tiempo real.
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Mientras se verifica el estado de autenticación, muestra un indicador de carga.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Si el 'snapshot' tiene datos, significa que hay un usuario autenticado.
        if (snapshot.hasData) {
          // Dirige al usuario a la pantalla principal de la aplicación.
          return const ContratistaListView();
        } else {
          // Si no hay datos, significa que el usuario no está autenticado.
          // Dirige al usuario a la pantalla de inicio de sesión.
          return const LoginScreen();
        }
      },
    );
  }
}