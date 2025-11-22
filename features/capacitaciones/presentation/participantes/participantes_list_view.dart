// ===============================================================
// 👥 LISTA DE PARTICIPANTES – Premium
// Autor: Victor Arroyo
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class ParticipantesListView extends StatelessWidget {
  final String capacitacionId;

  const ParticipantesListView({
    super.key,
    required this.capacitacionId,
  });

  Stream<QuerySnapshot> _stream() {
    return FirebaseFirestore.instance
        .collection('capacitaciones')
        .doc(capacitacionId)
        .collection('participantes')
        .orderBy('nombre')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Participantes"),
      ),

      // ========================================================
      // ✔ CORRECCIÓN #1 — nueva navegación usando GoRouter
      // ========================================================
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.person_add_alt_1),
        onPressed: () {
          context.push(
            '/capacitaciones/$capacitacionId/participantes/nuevo',
          );
        },
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _stream(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No hay participantes aún."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i];
              final asistio = d['asistio'] ?? false;

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    d['nombre'] ?? 'Sin nombre',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    d['cargo'] ?? '',
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                  trailing: Chip(
                    label: Text(asistio ? "Asistió" : "No asistió"),
                    backgroundColor:
                    asistio ? Colors.green.shade600 : Colors.red.shade600,
                    labelStyle: const TextStyle(color: Colors.white),
                  ),

                  // ========================================================
                  // ✔ CORRECCIÓN #2 — abrir detalle vía GoRouter
                  // ========================================================
                  onTap: () {
                    context.push(
                      '/capacitaciones/$capacitacionId/participantes/${d.id}',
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
