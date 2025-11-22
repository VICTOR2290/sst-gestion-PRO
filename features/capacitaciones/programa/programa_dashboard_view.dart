// ===============================================================
// 📊 PROGRAMA – Dashboard de Indicadores
// Autor: Victor Arroyo
// Descripción:
// Dashboard profesional del Programa de Capacitación.
// Muestra métricas globales, estado por meses y tipos de cursos.
// Sin colores hardcodeados, usando Theme.of(context).
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProgramaDashboardView extends StatelessWidget {
  final int year;

  const ProgramaDashboardView({
    super.key,
    required this.year,
  });

  // Obtiene TODO el programa del año
  Stream<QuerySnapshot> _streamItems() {
    return FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .doc(year.toString())
        .collection('meses')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: _streamItems(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final mesesDocs = snap.data?.docs ?? [];

          // Se acumula todo el contenido
          int total = 0;
          int realizadas = 0;
          int pendientes = 0;

          Map<String, int> tipoConteo = {};

          for (var mes in mesesDocs) {
            // CORRECCIÓN: Agregamos (as List?) para decirle a Dart que esto es una lista
            final items = (mes['items'] as List?) ?? [];

            // Ahora esta línea funcionará correctamente
            total += items.length;

            for (var c in items) {
              final estado = c['estado'] ?? 'Pendiente';
              final tipo = c['tipo'] ?? 'General';

              if (estado == 'Realizada') realizadas++;
              else pendientes++;

              tipoConteo[tipo] = (tipoConteo[tipo] ?? 0) + 1;
            }
          }

          final porcentaje = total == 0 ? 0 : ((realizadas / total) * 100).round();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [

              // =====================================================
              // 🔵 MÉTRICAS PRINCIPALES
              // =====================================================
              Text(
                "Indicadores $year",
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),

              _metricCard(
                context: context,
                title: "Capacitaciones Programadas",
                value: "$total",
                icon: Icons.school_rounded,
              ),
              _metricCard(
                context: context,
                title: "Realizadas",
                value: "$realizadas",
                icon: Icons.check_circle_rounded,
              ),
              _metricCard(
                context: context,
                title: "Pendientes",
                value: "$pendientes",
                icon: Icons.pending_actions_rounded,
              ),
              _metricCard(
                context: context,
                title: "Cumplimiento",
                value: "$porcentaje%",
                icon: Icons.timeline_rounded,
              ),

              const SizedBox(height: 12),

              // =====================================================
              // 🔶 TIPOS DE CAPACITACIÓN
              // =====================================================
              Text(
                "Tipos de capacitación",
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),

              ...tipoConteo.entries.map((e) {
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        e.value.toString(),
                        style: GoogleFonts.montserrat(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(e.key),
                  ),
                );
              }),

              const SizedBox(height: 20),
              Text(
                "Resumen por Mes",
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              // =====================================================
              // 🔹 CARDS RESUMEN DE CADA MES
              // =====================================================
              ...mesesDocs.map((m) {
                final nombreMes = m.id;
                final items = m['items'] ?? [];

                final real = items
                    .where((i) => (i['estado'] ?? '') == 'Realizada')
                    .length;

                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(
                      "Mes $nombreMes",
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text("Realizadas $real / ${items.length}"),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }

  // =============================================================
  // 🔧 WIDGET – Tarjeta de Métrica
  // =============================================================
  Widget _metricCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(icon,
                  size: 28, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                        fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
