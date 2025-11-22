// ===============================================================
// 🗓 PLANIFICACIÓN MENSUAL – Vista Premium
// Autor: Victor Arroyo
// Descripción:
// Lista todas las capacitaciones planificadas para un mes
// específico. Permite ver estado y abrir detalle.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PlanificacionMensualView extends StatelessWidget {
  final int mes;
  final String mesNombre;
  final int year;

  const PlanificacionMensualView({
    super.key,
    required this.mes,
    required this.mesNombre,
    required this.year,
  });

  Stream<QuerySnapshot> _stream() {
    return FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .doc(year.toString())
        .collection('meses')
        .doc(mes.toString().padLeft(2, '0'))
        .collection('items')
        .orderBy('fecha')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("$mesNombre $year"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _stream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text("No hay capacitaciones planificadas este mes."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final d = docs[index];

              final estado = d['estado'] ?? 'Pendiente';
              final color = estado == 'Realizada'
                  ? Colors.green.shade600
                  : Colors.orange.shade700;

              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    d['tema'] ?? 'Sin tema',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text("Responsable: ${d['responsable'] ?? '-'}"),
                  trailing: Chip(
                    label: Text(
                      estado,
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: color,
                  ),
                  onTap: () {
                    // abrir detalle después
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
