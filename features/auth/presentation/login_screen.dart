import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool loading = false;
  bool isLoginMode = true;

  void _toggleMode() {
    setState(() {
      isLoginMode = !isLoginMode;
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();
    });
  }

  Future<void> _authenticate() async {
    if (loading) return;

    if (!isLoginMode &&
        passwordController.text.trim() != confirmPasswordController.text.trim()) {
      _showError(customMessage: 'Las contraseñas no coinciden.');
      return;
    }

    setState(() => loading = true);

    try {
      if (isLoginMode) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        if (mounted) context.go('/home');
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        if (mounted) context.go('/home');
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showError(exception: e);
    } catch (_) {
      if (!mounted) return;
      _showError(customMessage: 'Ha ocurrido un error inesperado.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _showError({FirebaseAuthException? exception, String? customMessage}) {
    String errorMessage = customMessage ?? 'Error inesperado.';

    if (exception != null) {
      switch (exception.code) {
        case 'invalid-email':
          errorMessage = 'Correo electrónico inválido.';
          break;
        case 'user-not-found':
          errorMessage = 'No existe usuario con ese correo.';
          break;
        case 'wrong-password':
          errorMessage = 'Contraseña incorrecta.';
          break;
        case 'email-already-in-use':
          errorMessage = 'El correo ya está en uso.';
          break;
        case 'weak-password':
          errorMessage = 'Contraseña demasiado débil.';
          break;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const colorPrimario = Color(0xFF4CAF50);

    return Scaffold(
      // 🔥 Usamos SafeArea para que el contenido no se superponga con la barra de estado
      body: SafeArea(
        top: false, // Permitimos que el fondo de color suba hasta arriba
        child: Stack(
          children: [
            // ==========================================================
            // 🌅 FONDO GENERAL DE LA PANTALLA
            // ==========================================================
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x8AF0E4E4),
                    Color(0xFF505E52),
                    Color(0xFF566057),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // ==========================================================
            // 🖼️ BANNER SUPERIOR CURVADO CON IMAGEN DE FONDO
            // ==========================================================
            Align(
              alignment: Alignment.topCenter,
              child: ClipPath(
                clipper: _CurvedClipper(),
                child: Container(
                  height: 320, // Aumentamos un poco la altura para compensar el espacio del SafeArea
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: const AssetImage('assets/images/banner_sst_pro.png'),
                      fit: BoxFit.cover,
                      // 🔥 FILTRO DE COLOR ELIMINADO PARA MOSTRAR LA IMAGEN ORIGINAL
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40), // Espacio adicional para bajar el texto del borde superior
                        Text(
                          'SST Management',
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              const Shadow(blurRadius: 4.0, color: Colors.black54)
                            ],
                          ),
                        ),
                        Text(
                          'Innovando en Prevención 2025',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 15,
                            shadows: [
                              const Shadow(blurRadius: 2.0, color: Colors.black54)
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ==========================================================
            // 🧩 FORMULARIO CENTRAL
            // ==========================================================
            Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
                child: Column(
                  children: [
                    const SizedBox(height: 220), // Ajustamos la posición del card
                    Container(
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _buildInputDecoration(
                              label: 'Correo electrónico',
                              icon: Icons.email_outlined,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: passwordController,
                            obscureText: true,
                            decoration: _buildInputDecoration(
                              label: 'Contraseña',
                              icon: Icons.lock_outline,
                            ),
                          ),
                          if (!isLoginMode) ...[
                            const SizedBox(height: 16),
                            TextField(
                              controller: confirmPasswordController,
                              obscureText: true,
                              decoration: _buildInputDecoration(
                                label: 'Confirmar Contraseña',
                                icon: Icons.lock_clock_outlined,
                              ),
                            ),
                          ],
                          const SizedBox(height: 26),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorPrimario,
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 4,
                            ),
                            onPressed: loading ? null : _authenticate,
                            child: loading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text(
                              isLoginMode
                                  ? 'Iniciar sesión'
                                  : 'Registrar cuenta',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: loading ? null : _toggleMode,
                            child: Text(
                              isLoginMode
                                  ? '¿No tenés cuenta? Crear nueva cuenta'
                                  : '¿Ya tenés cuenta? Iniciar sesión',
                              style: GoogleFonts.poppins(
                                color: colorPrimario,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Divider(height: 24),
                          TextButton.icon(
                            onPressed: () async {
                              await FirebaseAuth.instance.signOut();
                            },
                            icon: const Icon(Icons.switch_account_outlined,
                                color: Colors.grey),
                            label: Text(
                              'Cambiar cuenta',
                              style:
                              GoogleFonts.poppins(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF4CAF50)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF4CAF50), width: 1.5),
      ),
      filled: true,
      fillColor: const Color(0xFFF8F8F8),
    );
  }
}

// ==========================================================
// 🎨 CLIPPER PERSONALIZADO (CURVA SUPERIOR)
// ==========================================================
class _CurvedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    // La curva ahora empieza desde el borde superior, no baja primero
    path.lineTo(0, size.height - 80); // Profundidad de la curva
    path.quadraticBezierTo(
      size.width / 2,
      size.height, // El punto más bajo de la curva
      size.width,
      size.height - -50, // Profundidad de la curva
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}