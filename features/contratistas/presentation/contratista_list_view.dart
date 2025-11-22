// ===============================================================
// 🧱 VISTA – Listado de Contratistas
// Autor: Victor Arroyo
// Descripción:
// Muestra una lista en tiempo real de los contratistas desde Firestore.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sst_management/core/widgets/base_screen.dart';

class ContratistaListView extends StatelessWidget {
  const ContratistaListView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: "Contratistas",
      actions: [
        IconButton(
          icon: const Icon(Icons.add_rounded),
          tooltip: "Nuevo Contratista",
          onPressed: () => context.push('/contratistas/form'),
        ),
      ],
      // ▼▼▼ USAMOS STREAMBUILDER PARA DATOS EN TIEMPO REAL ▼▼▼
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('contratistas')
            .orderBy('razonSocial_lowercase') // Ordenar alfabéticamente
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
              child: Text(
                "No hay contratistas registrados.",
                style: GoogleFonts.poppins(color: Colors.grey[600]),
              ),
            );
          }

          final contratistas = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: contratistas.length,
            itemBuilder: (_, index) {
              final doc = contratistas[index];
              final data = doc.data() as Map<String, dynamic>;
              final logoUrl = data['logoUrl'] as String?;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: theme.colorScheme.surfaceVariant,
                    backgroundImage: (logoUrl != null && logoUrl.isNotEmpty)
                        ? NetworkImage(logoUrl)
                        : null,
                    child: (logoUrl == null || logoUrl.isEmpty)
                        ? const Icon(Icons.business_rounded)
                        : null,
                  ),
                  title: Text(
                    data['razonSocial'] ?? 'Sin Razón Social',
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    data['ruc'] ?? 'Sin RUC',
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () {
                    // Navegamos a la pantalla de detalles pasando el ID
                    context.push('/contratistas/${doc.id}');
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