// ===============================================================
// 👤 PROFILE SCREEN – SST Management (Edición Empresarial Premium)
// Autor: Victor Arroyo
// Descripción:
// Perfil de usuario con opciones de tema, seguridad y cierre de sesión.
// Adaptativo, moderno, coherente con el theme global y preparado para ampliación.
// ===============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sst_management/core/providers/theme_provider.dart';
import 'package:sst_management/core/widgets/base_screen.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = FirebaseAuth.instance.currentUser;
    final currentTheme = ref.watch(themeModeProvider);

    return BaseScreen(
      title: 'Perfil de Usuario',
      actions: [
        IconButton(
          tooltip: 'Cerrar sesión',
          icon: const Icon(Icons.logout_rounded),
          color: theme.colorScheme.error,
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) context.go('/login');
          },
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          const SizedBox(height: 10),

          // 👤 Datos del usuario
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor:
                  theme.colorScheme.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.person_outline,
                    color: theme.colorScheme.primary,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.email ?? "Usuario Anónimo",
                  style: GoogleFonts.montserrat(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  "SST Management 2025",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
          _buildSectionTitle("Configuración", theme),

          // 🌓 Cambiar tema
          _buildThemeSelector(ref, currentTheme, theme),

          // 🔒 Cambiar contraseña
          _ProfileTile(
            icon: Icons.lock_outline,
            title: "Cambiar contraseña",
            subtitle: "Actualizar credenciales de acceso",
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Función en desarrollo 🔐')),
            ),
          ),

          // 🧾 Políticas
          _ProfileTile(
            icon: Icons.privacy_tip_outlined,
            title: "Política de privacidad",
            subtitle: "Ver términos y condiciones",
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Redirigiendo a política...')),
            ),
          ),

          const SizedBox(height: 20),
          _buildSectionTitle("Cuenta", theme),

          // 🚪 Cerrar sesión (reforzado)
          _ProfileTile(
            icon: Icons.logout_rounded,
            title: "Cerrar sesión",
            subtitle: "Finalizar sesión actual",
            color: theme.colorScheme.error,
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  // ===============================================================
  // 🧩 Selector de tema coherente con provider global
  // ===============================================================
  Widget _buildThemeSelector(
      WidgetRef ref,
      ThemeMode currentTheme,
      ThemeData theme,
      ) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tema de la aplicación",
              style: GoogleFonts.montserrat(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: const Text("Claro"),
                  selected: currentTheme == ThemeMode.light,
                  onSelected: (_) => ref
                      .read(themeModeProvider.notifier)
                      .setTheme(ThemeMode.light),
                ),
                ChoiceChip(
                  label: const Text("Oscuro"),
                  selected: currentTheme == ThemeMode.dark,
                  onSelected: (_) => ref
                      .read(themeModeProvider.notifier)
                      .setTheme(ThemeMode.dark),
                ),
                ChoiceChip(
                  label: const Text("Automático"),
                  selected: currentTheme == ThemeMode.system,
                  onSelected: (_) => ref
                      .read(themeModeProvider.notifier)
                      .setTheme(ThemeMode.system),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===============================================================
  // 🧩 Título de sección
  // ===============================================================
  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

// ===============================================================
// 🧱 COMPONENTE TILE PERSONALIZADO
// ===============================================================
class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: theme.colorScheme.surface,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
          (color ?? theme.colorScheme.primary).withOpacity(0.15),
          child: Icon(icon, color: color ?? theme.colorScheme.primary),
        ),
        title: Text(
          title,
          style: GoogleFonts.montserrat(
            color: color ?? theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
            fontSize: 13,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
