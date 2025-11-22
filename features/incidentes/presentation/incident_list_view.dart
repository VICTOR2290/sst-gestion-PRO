// ===============================================================
// 📊 LISTA DE INCIDENTES / ACCIDENTES / AMBIENTALES
// Vista profesional, con navegación y acciones rápidas
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class IncidentListView extends StatelessWidget {
  const IncidentListView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("incidentes_sst")
          .orderBy("generales.fecha", descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(
            child: Text(
              "No existen reportes cargados.",
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final String id = doc.id;
            final data = doc.data() as Map<String, dynamic>;

            final tipo = data["tipo"] ?? "N/A";
            final generales = data["generales"] ?? {};
            final fecha = (generales["fecha"] as Timestamp?)?.toDate();
            final lugar = generales["lugar"] ?? "Sin lugar";
            final nombre = generales["nombre"] ?? "Sin nombre";

            final tipoColor = _tipoColor(tipo);
            final tipoIcon = _tipoIcon(tipo);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: tipoColor.withOpacity(0.35)),
              ),
              child: GestureDetector(
                onTap: () {
                  // 👉 Detalle del incidente
                  context.push("/incidentes/detalle/$id");
                },
                onLongPress: () {
                  // 👉 Menú Editar / Eliminar
                  _showMenu(context, id);
                },
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor: tipoColor.withOpacity(0.15),
                    child: Icon(tipoIcon, color: tipoColor, size: 28),
                  ),
                  title: Text(
                    lugar,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        "Reporta: $nombre",
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        fecha != null
                            ? DateFormat("dd/MM/yyyy HH:mm").format(fecha)
                            : "Sin fecha",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                  trailing: Chip(
                    label: Text(
                      tipo,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: tipoColor.withOpacity(0.15),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =======================================================
  //  MENÚ DE ACCIONES (EDITAR / ELIMINAR)
  // =======================================================
  void _showMenu(BuildContext context, String id) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text("Editar reporte"),
                onTap: () {
                  Navigator.pop(context);
                  context.push("/incidentes/editar/$id");
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("Eliminar"),
                onTap: () {
                  Navigator.pop(context);
                  _confirmarEliminar(context, id);
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text("Cancelar"),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  // =======================================================
  //  CONFIRMAR ELIMINAR
  // =======================================================
  void _confirmarEliminar(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmar eliminación"),
          content:
          const Text("¿Deseas eliminar este reporte de SST permanentemente?"),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection("incidentes_sst")
                    .doc(id)
                    .delete();

                if (context.mounted) {
                  Navigator.pop(context); // cerrar diálogo
                }
              },
            ),
          ],
        );
      },
    );
  }

  // =======================================================
  //  ICONOS Y COLORES SEGÚN TIPO
  // =======================================================
  Color _tipoColor(String tipo) {
    switch (tipo) {
      case "Accidente":
        return Colors.red.shade600;
      case "Incidente":
        return Colors.orange.shade700;
      case "Ambiental":
        return Colors.green.shade700;
      default:
        return Colors.grey;
    }
  }

  IconData _tipoIcon(String tipo) {
    switch (tipo) {
      case "Accidente":
        return Icons.personal_injury_outlined;
      case "Incidente":
        return Icons.warning_amber_rounded;
      case "Ambiental":
        return Icons.eco_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
