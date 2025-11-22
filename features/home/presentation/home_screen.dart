// ===============================================================
// 🏠 HOME SCREEN – SST GESTIÓN PRO (VERSIÓN CORREGIDA)
// ===============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // 🎯 DATOS DINÁMICOS EN TIEMPO REAL
  final Map<String, dynamic> _metricsData = {
    'cumplimiento_iper': 92,
    'capacitaciones_activas': 14,
    'incidentes_reportados': 3,
    'analisis_iper_realizados': 8,
    'contratistas_regla': 26,
    'inspecciones_sst': 8,
    'epp_entregados': 148,
    'accidentes_laborales': 2,
    'evaluaciones_medicas': 17,
    'planes_accion': 5,
    'documentos_legales': 13,
    'auditorias_internas': 4,
  };

  // 🎯 CONFIGURACIÓN UNIFICADA DE CARDS
  final List<CardConfig> _cardsConfig = [
    CardConfig(
      title: "Cumplimiento IPER",
      valueKey: "cumplimiento_iper",
      suffix: "%",
      icon: Icons.shield,
      color: Colors.blue,
      route: '/iper',
    ),
    CardConfig(
      title: "Capacitaciones",
      valueKey: "capacitaciones_activas",
      icon: Icons.school,
      color: Colors.purple,
      route: '/capacitaciones',
    ),
    CardConfig(
      title: "Incidentes",
      valueKey: "incidentes_reportados",
      icon: Icons.warning,
      color: Colors.orange,
      route: '/incidentes',
    ),
    CardConfig(
      title: "Análisis IPER",
      valueKey: "analisis_iper_realizados",
      icon: Icons.health_and_safety,
      color: Colors.green,
      route: '/iper',
    ),
    CardConfig(
      title: "Contratistas",
      valueKey: "contratistas_regla",
      icon: Icons.business,
      color: Colors.indigo,
      route: '/contratistas',
    ),
    CardConfig(
      title: "Inspecciones",
      valueKey: "inspecciones_sst",
      icon: Icons.checklist,
      color: Colors.teal,
      route: '/inspecciones',
    ),
    CardConfig(
      title: "Equipos EPP",
      valueKey: "epp_entregados",
      icon: Icons.construction,
      color: Colors.cyan,
      route: '/epp',
    ),
    CardConfig(
      title: "Accidentes",
      valueKey: "accidentes_laborales",
      icon: Icons.local_hospital,
      color: Colors.red,
      route: '/accidentes',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final usuario = GoRouterState.of(context).extra as String? ?? "Usuario";

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Stack(
          children: [
            // ==========================================================
            // 🌄 HEADER CURVADO CON IMAGEN DE FONDO + OVERLAY OSCURO
            // ==========================================================
            ClipPath(
              clipper: _CurvedHeaderClipper(),
              child: Container(
                height: 250,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/banner1_sst_pro.png"),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black.withOpacity(0.45),   // Control del oscurecimiento
                      BlendMode.darken,                 // Mezcla correcta
                    ),
                  ),
                ),

                child: Container(
                  // Overlay oscuro para legibilidad
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.0),
                        Colors.black.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SST Gestión Pro',
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Innovando en Prevención y Bienestar Laboral',
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),

                        // ==========================
                        // ✔ AVATAR + USUARIO DINÁMICO
                        // ==========================
                        Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                  bottom: 25), // avatar más elevado
                              child: CircleAvatar(
                                radius: 30,
                                backgroundColor:
                                Colors.white.withOpacity(0.15),
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bienvenido,',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),

                                // 👉 Aquí se ve el usuario dinámico
                                Text(
                                  usuario,
                                  style: GoogleFonts.montserrat(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ==========================================================
            // 🧱 CONTENIDO PRINCIPAL
            // ==========================================================
            Padding(
              padding: const EdgeInsets.only(top: 250), // Ajustado por header reducido
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildSectionTitle("Indicadores de Seguridad", theme.colorScheme.onSurface),
                  const SizedBox(height: 18),

                  // 🎯 GRID COMPACTO SIN OVERFLOW
                  GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12, // Reducido
                      mainAxisSpacing: 12,  // Reducido
                      childAspectRatio: 1.0, // Más cuadrado para evitar overflow
                    ),
                    itemCount: _cardsConfig.length,
                    itemBuilder: (context, index) {
                      final config = _cardsConfig[index];
                      final value = _metricsData[config.valueKey];

                      return _CompactSSTCard(
                        config: config,
                        value: value,
                        onTap: () => context.push(config.route),
                      );
                    },
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),

            // ==========================================================
            // 🧭 BOTTOM NAVIGATION
            // ==========================================================
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 70, // Reducido ligeramente
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withOpacity(0.4)
                          : Colors.black.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _navItem(Icons.home_rounded, "Inicio", 0, theme),
                    _navItem(Icons.analytics_outlined, "Reportes", 1, theme),
                    _navItem(Icons.person_outline, "Perfil", 2, theme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: GoogleFonts.montserrat(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 16, // Reducido
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index, ThemeData theme) {
    final isSelected = _selectedIndex == index;
    final primary = theme.colorScheme.primary;
    final onSurface = theme.colorScheme.onSurface;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
        if (index == 2) context.push('/perfil');
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? primary.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? primary : onSurface.withOpacity(0.6),
              size: 22, // Reducido
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10, // Reducido
                fontWeight: FontWeight.w500,
                color: isSelected ? primary : onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🎯 CONFIGURACIÓN PARA CADA CARD
class CardConfig {
  final String title;
  final String valueKey;
  final String? suffix;
  final IconData icon;
  final Color color;
  final String route;

  CardConfig({
    required this.title,
    required this.valueKey,
    this.suffix,
    required this.icon,
    required this.color,
    required this.route,
  });
}

// 🎯 CARD COMPACTA SIN OVERFLOW
class _CompactSSTCard extends StatelessWidget {
  final CardConfig config;
  final dynamic value;
  final VoidCallback onTap;

  const _CompactSSTCard({
    required this.config,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.colorScheme.surface;
    final textColor = theme.colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12), // Reducido
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: config.color.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 🎯 HEADER COMPACTO
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6), // Reducido
                  decoration: BoxDecoration(
                    color: config.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(config.icon,
                      color: config.color,
                      size: 20 // Reducido
                  ),
                ),
                // 🔥 INDICADOR DE ESTADO (opcional)
                if (config.suffix == "%")
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: (value ?? 0) >= 90 ? Colors.green.withOpacity(0.2)
                          : (value ?? 0) >= 70 ? Colors.orange.withOpacity(0.2)
                          : Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      (value ?? 0) >= 90 ? "✓"
                          : (value ?? 0) >= 70 ? "~"
                          : "!",
                      style: TextStyle(
                        color: (value ?? 0) >= 90 ? Colors.green
                            : (value ?? 0) >= 70 ? Colors.orange
                            : Colors.red,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),

            // 🎯 CONTENIDO PRINCIPAL
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // VALOR PRINCIPAL
                  Text(
                    '${value ?? 0}${config.suffix ?? ""}',
                    style: GoogleFonts.montserrat(
                      fontSize: 18, // Reducido
                      fontWeight: FontWeight.bold,
                      color: config.color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // TÍTULO
                  Text(
                    config.title,
                    style: GoogleFonts.poppins(
                      fontSize: 12, // Reducido
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // 🎯 BARRA DE PROGRESO (solo para porcentajes)
            if (config.suffix == "%")
              Column(
                children: [
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (value ?? 0) / 100,
                    backgroundColor: config.color.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(config.color),
                    borderRadius: BorderRadius.circular(4),
                    minHeight: 4, // Reducido
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// 🎨 CLIPPER HEADER CURVADO
class _CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40); // Reducido
    path.quadraticBezierTo(
        size.width / 2, size.height, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}