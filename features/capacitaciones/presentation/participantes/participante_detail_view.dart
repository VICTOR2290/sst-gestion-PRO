// ===============================================================
// 👤 DETALLE DE PARTICIPANTE – Premium
// Autor: Victor Arroyo
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class ParticipanteDetailView extends StatelessWidget {
  final String capacitacionId;
  final String participanteId;

  const ParticipanteDetailView({
    super.key,
    required this.capacitacionId,
    required this.participanteId,
  });

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance
        .collection("capacitaciones")
        .doc(capacitacionId)
        .collection("participantes")
        .doc(participanteId);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Participante"),
        actions: [

          // ============================================================
          // ✔ BOTÓN EDITAR (router oficial)
          // ============================================================
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.push(
                '/capacitaciones/$capacitacionId/participantes/$participanteId/editar',
              );
            },
          ),

          // ============================================================
          // ✔ BOTÓN ELIMINAR
          // ============================================================
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
            onPressed: () async {
              final confirmar = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Eliminar participante"),
                  content: const Text(
                    "¿Deseas eliminar este participante? Esta acción no se puede deshacer.",
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancelar")),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Eliminar",
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );

              if (confirmar == true) {
                await ref.delete();
                if (context.mounted) context.pop();
              }
            },
          ),
        ],
      ),

      // ============================================================
      // ✔ DATOS EN TIEMPO REAL
      // ============================================================
      body: StreamBuilder<DocumentSnapshot>(
        stream: ref.snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.data!.exists) {
            return const Center(
              child: Text("El participante no existe."),
            );
          }

          final data = snap.data!.data() as Map<String, dynamic>;

          final nombre = data["nombre"] ?? "Sin nombre";
          final cargo = data["cargo"] ?? "";
          final cedula = data["cedula"] ?? "";
          final asistio = data["asistio"] ?? false;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                nombre,
                style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              _item("Cargo", cargo),
              _item("Cédula", cedula),
              _item("Asistencia", asistio ? "Asistió" : "No asistió"),

              const SizedBox(height: 20),

              // ============================================================
              // ✔ CHIP ESTADO
              // ============================================================
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text(asistio ? "Asistió" : "No asistió"),
                  backgroundColor:
                  asistio ? Colors.green.shade600 : Colors.red.shade600,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // ITEM ESTILO PREMIUM – NO SE CAMBIA NADA
  // ============================================================
  Widget _item(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: GoogleFonts.poppins(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
