// ===============================================================
// 📅 PLANIFICACIÓN ANUAL – Vista Premium
// Autor: Victor Arroyo
// Descripción:
// Muestra todos los meses del año y la cantidad de capacitaciones
// planificadas, realizadas y pendientes.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sst_management/features/capacitaciones/programa/plan/planificacion_mensual_view.dart';

class PlanificacionAnualView extends StatelessWidget {
  final int year;

  const PlanificacionAnualView({
    super.key,
    required this.year,
  });

  Stream<QuerySnapshot> _streamMes(int mes) {
    return FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .doc(year.toString())
        .collection('meses')
        .doc(mes.toString().padLeft(2, '0'))
        .collection('items')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final meses = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 12,
      itemBuilder: (context, index) {
        final mes = index + 1;
        final mesNombre = meses[index];

        return StreamBuilder<QuerySnapshot>(
          stream: _streamMes(mes),
          builder: (context, snap) {
            final docs = snap.data?.docs ?? [];

            final realizadas =
                docs.where((d) => (d['estado'] ?? '') == 'Realizada').length;
            final pendientes =
                docs.where((d) => (d['estado'] ?? '') == 'Pendiente').length;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(
                  mesNombre,
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                subtitle: Text(
                  "Realizadas: $realizadas • Pendientes: $pendientes • Total: ${docs.length}",
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlanificacionMensualView(
                        mes: mes,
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
    );
  }
}
