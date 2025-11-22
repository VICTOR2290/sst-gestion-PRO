// ===============================================================
// 📘 DETALLE DEL PROGRAMA – Vista Premium
// Autor: Victor Arroyo
// Descripción:
// Muestra toda la información de un ítem del Programa
// (tema, responsable, fecha tentativa, estado, notas).
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProgramaDetailView extends StatelessWidget {
  final int year;
  final int mes;
  final String itemId;

  const ProgramaDetailView({
    super.key,
    required this.year,
    required this.mes,
    required this.itemId,
  });

  Future<DocumentSnapshot<Map<String, dynamic>>> _load() async {
    return FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .doc(year.toString())
        .collection('meses')
        .doc(mes.toString().padLeft(2, '0'))
        .collection('items')
        .doc(itemId)
        .get();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle del Programa"),
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("No se encontró el registro."));
          }

          final data = snapshot.data!.data()!;
          final estado = data['estado'] ?? 'Pendiente';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // =========================================================
                    // 📝 TÍTULO
                    // =========================================================
                    Text(
                      data['tema'] ?? 'Sin tema',
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),

                    // =========================================================
                    // 🧩 DATOS GENERALES
                    // =========================================================

                    _row(
                      context,
                      icon: Icons.person_outline,
                      label: "Responsable",
                      value: data['responsable'] ?? "-",
                    ),

                    _row(
                      context,
                      icon: Icons.calendar_month_outlined,
                      label: "Fecha tentativa",
                      value: data['fecha'] ?? "No definida",
                    ),

                    _row(
                      context,
                      icon: Icons.flag_circle_outlined,
                      label: "Estado",
                      value: estado,
                      chip: true,
                    ),

                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),

                    // =========================================================
                    // 🗒️ NOTAS
                    // =========================================================
                    Text(
                      "Notas / Observaciones",
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 6),

                    Text(
                      data['notas']?.toString().isNotEmpty == true
                          ? data['notas']
                          : "Sin observaciones.",
                      style: GoogleFonts.poppins(fontSize: 14, height: 1.4),
                    ),

                    const SizedBox(height: 20),

                    // =========================================================
                    // 📌 MARCA VISUAL DEL MES
                    // =========================================================
                    Align(
                      alignment: Alignment.centerRight,
                      child: Chip(
                        label: Text(
                          "Mes ${mes.toString().padLeft(2, '0')} / $year",
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: theme.colorScheme.secondaryContainer,
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // =============================================================
  // 🔧 WIDGET – Fila de información
  // =============================================================
  Widget _row(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        bool chip = false,
      }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 24),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: theme.colorScheme.outline,
                  ),
                ),
                const SizedBox(height: 4),

                chip
                    ? Chip(
                  label: Text(
                    value,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: theme.colorScheme.primary,
                )
                    : Text(
                  value,
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
