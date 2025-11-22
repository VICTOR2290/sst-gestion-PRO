// ===============================================================
// 📂 EVIDENCIAS LIST VIEW – PREMIUM
// Autor: Victor Arroyo
// Descripción:
// Lista todas las evidencias de una capacitación con miniaturas,
// íconos inteligentes y navegación al detalle.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class EvidenciasListView extends StatelessWidget {
  final String capacitacionId;

  const EvidenciasListView({
    super.key,
    required this.capacitacionId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Evidencias"),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(
            '/capacitaciones/$capacitacionId/evidencias/nueva',
          );
        },
        label: const Text("Nueva evidencia"),
        icon: const Icon(Icons.add_a_photo_rounded),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("capacitaciones")
            .doc(capacitacionId)
            .collection("evidencias")
            .orderBy("creado", descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No hay evidencias aún.\nAgrega la primera evidencia.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.grey[600]),
              ),
            );
          }

          final evidencias = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: evidencias.length,
            itemBuilder: (context, index) {
              final doc = evidencias[index];
              final data = doc.data() as Map<String, dynamic>;

              final tipo = data["tipo"] ?? "otro";
              final url = data["url"] ?? "";
              final nombre = data["nombre"] ?? "Sin nombre";

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: _buildPreview(tipo, url),
                  title: Text(
                    nombre,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    tipo.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),

                  // ====================================================
                  // ✔ CORRECCIÓN #1 — Ruta correcta al detalle
                  // ====================================================
                  onTap: () {
                    context.push(
                      '/capacitaciones/$capacitacionId/evidencias/${doc.id}',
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

  // -------------------------------------------------------------
  // PREVIEW INTELIGENTE PARA CADA TIPO DE ARCHIVO
  // -------------------------------------------------------------
  Widget _buildPreview(String tipo, String url) {
    switch (tipo) {
      case "imagen":
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            url,
            width: 55,
            height: 55,
            fit: BoxFit.cover,
          ),
        );

      case "pdf":
        return Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.picture_as_pdf,
              size: 36, color: Colors.red),
        );

      case "video":
        return Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.videocam_rounded,
              size: 32, color: Colors.blue),
        );

      default:
        return Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.insert_drive_file,
              size: 32, color: Colors.grey),
        );
    }
  }
}
