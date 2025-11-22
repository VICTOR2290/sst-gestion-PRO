// ===============================================================
// 📆 SELECTOR DE AÑOS – Programa de Capacitación (CORREGIDO)
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_wrapper_view.dart';

class ProgramaYearsView extends StatelessWidget {
  final bool inWrapper;

  const ProgramaYearsView({
    super.key,
    this.inWrapper = false,
  });

  // ✅ CONSULTA CORREGIDA - Sin ordenamiento problemático
  Stream<QuerySnapshot> _streamAnios() {
    return FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .snapshots(); // ❌ QUITAR el orderBy que causa problemas
  }

  // ✅ PROCESAR Y ORDENAR LOCALMENTE
  List<QueryDocumentSnapshot> _ordenarDocs(List<QueryDocumentSnapshot> docs) {
    docs.sort((a, b) {
      final yearA = int.tryParse(a.id) ?? 0;
      final yearB = int.tryParse(b.id) ?? 0;
      return yearB.compareTo(yearA); // Orden descendente localmente
    });
    return docs;
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<QuerySnapshot>(
      stream: _streamAnios(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 50),
                const SizedBox(height: 16),
                Text(
                  "Error cargando datos",
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  "Configurando índices...",
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final docs = snap.data?.docs ?? [];
        final docsOrdenados = _ordenarDocs(docs);

        if (docsOrdenados.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                inWrapper
                    ? "No hay años cargados todavía.\nVe a la vista completa para crear el primero."
                    : "No hay años cargados todavía.\nPulsa + para crear el primero.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docsOrdenados.length,
          itemBuilder: (_, i) {
            final d = docsOrdenados[i];
            final year = int.tryParse(d.id) ?? 0;

            if (year == 0) return const SizedBox();

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  "$year",
                  style: GoogleFonts.montserrat(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  "Planificación anual del programa",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProgramaCapacitacionWrapperView(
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

  @override
  Widget build(BuildContext context) {
    if (!inWrapper) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            "Programa de Capacitación",
            style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
          ),
        ),
        body: _buildContent(context),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final now = DateTime.now().year;
            try {
              await FirebaseFirestore.instance
                  .collection('programa_capacitacion')
                  .doc(now.toString())
                  .set({
                'year': now,
                'creado': FieldValue.serverTimestamp(),
              });

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Año $now creado exitosamente")),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error al crear año: $e")),
                );
              }
            }
          },
          child: const Icon(Icons.add),
        ),
      );
    }

    return _buildContent(context);
  }
}