// ===============================================================
// 📅 PROGRAMA – Selector de Meses (Vista Premium) + Integración Firestore
// Autor: Victor Arroyo
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:sst_management/features/capacitaciones/programa/plan/planificacion_mensual_view.dart';

class ProgramaMonthsView extends StatelessWidget {
  final int year;

  const ProgramaMonthsView({
    super.key,
    required this.year,
  });

  // ===============================================================
  // Lee los meses del año (1–12) en Firestore
  // ===============================================================
  Stream<List<int>> _streamMeses() {
    return FirebaseFirestore.instance
        .collection("programa_capacitacion")
        .doc(year.toString())
        .snapshots()
        .map((doc) {
      if (!doc.exists) return [];

      // Firestore no lista subcolecciones aquí → no importa.
      // Hacemos 1–12 porque los meses siempre son fijos.
      return List.generate(12, (i) => i + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final meses = const [
      "Enero",
      "Febrero",
      "Marzo",
      "Abril",
      "Mayo",
      "Junio",
      "Julio",
      "Agosto",
      "Septiembre",
      "Octubre",
      "Noviembre",
      "Diciembre",
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Meses del Año $year",
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
      ),

      // ===============================================================
      // LISTA DE MESES
      // ===============================================================
      body: StreamBuilder<List<int>>(
        stream: _streamMeses(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final mesesList = snap.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: mesesList.length,
            itemBuilder: (context, index) {
              final mesNumero = mesesList[index];
              final mesNombre = meses[mesNumero - 1];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: cs.primary.withOpacity(0.12),
                    child: Text(
                      mesNumero.toString(),
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        color: cs.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    mesNombre,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                    ),
                  ),
                  subtitle: Text(
                    "Planificación del mes",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),

                  // 🔥 Abre la planificación mensual
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlanificacionMensualView(
                          mes: mesNumero,
                          mesNombre: mesNombre,
                          year: year,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
