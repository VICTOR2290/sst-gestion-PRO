// ===============================================================
// 👨‍💼 VISTA – Listado de Colaboradores de Contratista
// Autor: Victor Arroyo
// Descripción: Muestra una lista en tiempo real de los colaboradores
//              de un contratista específico.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

// Este widget es el que se muestra en una de las pestañas
// del dashboard del contratista.

class ColaboradorContratistaListView extends StatelessWidget {
  final String contratistaId;

  const ColaboradorContratistaListView({
    super.key,
    required this.contratistaId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('contratistas')
          .doc(contratistaId)
          .collection('colaboradores')
          .orderBy('nombreCompleto')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                "Aún no hay colaboradores registrados.\nPresiona el botón '+' para añadir el primero.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 16, height: 1.5),
              ),
            ),
          );
        }

        final colaboradores = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 80), // Padding para el FAB
          itemCount: colaboradores.length,
          itemBuilder: (_, index) {
            final doc = colaboradores[index];
            final data = doc.data() as Map<String, dynamic>;
            final fotoUrl = data['fotoUrl'] as String?;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: theme.colorScheme.surfaceVariant,
                  backgroundImage: (fotoUrl != null && fotoUrl.isNotEmpty) ? NetworkImage(fotoUrl) : null,
                  child: (fotoUrl == null || fotoUrl.isEmpty) ? const Icon(Icons.person_outline) : null,
                ),
                title: Text(
                  data['nombreCompleto'] ?? 'Sin Nombre',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  "DNI: ${data['ci'] ?? 'No especificado'}",
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                ),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () {
                  // =================================================
                  // ▼▼▼ ¡ESTA ES LA LÍNEA QUE SOLUCIONA EL FLUJO! ▼▼▼
                  // =================================================
                  context.push('/contratistas/$contratistaId/colaboradores/detalle/${doc.id}');
                },
              ),
            );
          },
        );
      },
    );
  }
}