// ===============================================================
// 📋 LISTA – Años del Programa de Capacitación (FIXED)
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class ProgramaListView extends StatelessWidget {
  const ProgramaListView({super.key});

  Stream<QuerySnapshot> _streamAnios() {
    return FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .orderBy(FieldPath.documentId, descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: StreamBuilder<QuerySnapshot>(
        stream: _streamAnios(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text("No hay años registrados en el programa."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final year = docs[index].id;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer.withOpacity(0.3),
                    child: Text(
                      year,
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    "Año $year",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                    ),
                  ),
                  subtitle: Text(
                    "Planificación anual, mensual, dashboard y reportes",
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _abrirOpciones(context, int.parse(year)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _abrirOpciones(BuildContext context, int year) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text("Ver planificación anual"),
            onTap: () {
              Navigator.pop(context);
              context.push("/planificacion/anual/$year");
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart_rounded),
            title: const Text("Dashboard del Programa"),
            onTap: () {
              Navigator.pop(context);
              context.push("/programa/dashboard/$year");
            },
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: const Text("Generar Reporte PDF"),
            onTap: () {
              Navigator.pop(context);
              context.push("/programa/reportes/$year");
            },
          ),
        ],
      ),
    );
  }
}
