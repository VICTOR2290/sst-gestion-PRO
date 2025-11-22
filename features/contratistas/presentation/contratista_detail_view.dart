// ===============================================================
// 🧱 VISTA – Detalle de Contratista (con Pestañas)
// Autor: Victor Arroyo
// Descripción: Muestra los detalles de un contratista usando un TabBar
//              para organizar la información en pestañas.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

// --- Vistas de las Pestañas ---
import 'package:sst_management/features/contratistas/presentation/contratista_dashboard_view.dart';

class ContratistaDetailView extends StatelessWidget {
  final String contratistaId;

  const ContratistaDetailView({
    super.key,
    required this.contratistaId,
  });

  // --- Lógica para Eliminar Contratista (sin cambios) ---
  Future<void> _eliminarContratista(BuildContext context, Map<String, dynamic> contratistaData) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar a "${contratistaData['razonSocial'] ?? ''}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      try {
        await FirebaseFirestore.instance.collection('contratistas').doc(contratistaId).delete();
        scaffoldMessenger.showSnackBar(const SnackBar(content: Text('✅ Contratista eliminado.'), backgroundColor: Colors.green));
        router.pop();
      } catch (e) {
        scaffoldMessenger.showSnackBar(SnackBar(content: Text('❌ Error al eliminar: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance.collection('contratistas').doc(contratistaId).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(body: Center(child: Text("No se encontró el contratista.")));
        }

        final data = snapshot.data!.data()!;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(data['razonSocial'] ?? 'Detalle', overflow: TextOverflow.ellipsis),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  tooltip: 'Editar Contratista',
                  onPressed: () => context.push('/contratistas/form', extra: contratistaId),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
                  tooltip: 'Eliminar Contratista',
                  onPressed: () => _eliminarContratista(context, data),
                ),
              ],
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Empresa', icon: Icon(Icons.business_rounded)),
                  Tab(text: 'Dashboard', icon: Icon(Icons.dashboard_rounded)),
                  Tab(text: 'Colaboradores', icon: Icon(Icons.groups_2_rounded)),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _ContratistaEmpresaTabView(contratistaData: data),
                ContratistaDashboardView(contratistaId: contratistaId, contratistaData: data),
                _ColaboradorListTabView(contratistaId: contratistaId),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () {
                context.push('/contratistas/$contratistaId/colaboradores/nuevo');
              },
              label: const Text('Colaborador'),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              tooltip: 'Añadir Nuevo Colaborador',
            ),
          ),
        );
      },
    );
  }
}

// ===============================================================
// 🧩 WIDGETS PRIVADOS PARA LAS PESTAÑAS
// ===============================================================

// --- Pestaña 1: Vista de la Empresa ---
class _ContratistaEmpresaTabView extends StatelessWidget {
  final Map<String, dynamic> contratistaData;
  const _ContratistaEmpresaTabView({required this.contratistaData});

  @override
  Widget build(BuildContext context) {
    final data = contratistaData;
    final logoUrl = data['logoUrl'] as String?;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                backgroundImage: (logoUrl != null && logoUrl.isNotEmpty) ? NetworkImage(logoUrl) : null,
                child: (logoUrl == null || logoUrl.isEmpty) ? const Icon(Icons.business_rounded, size: 30) : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  data['razonSocial'] ?? 'Sin Razón Social',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 20, color: Theme.of(context).colorScheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          _buildDetailRow(icon: Icons.badge_outlined, label: "RUC", value: data['ruc'] ?? 'No especificado'),
          _buildDetailRow(icon: Icons.person_outline, label: "Responsable", value: data['responsable'] ?? 'No especificado'),
          _buildDetailRow(icon: Icons.email_outlined, label: "Correo Electrónico", value: data['email'] ?? 'No especificado'),
          _buildDetailRow(icon: Icons.phone_outlined, label: "Teléfono", value: data['telefono'] ?? 'No especificado'),
          _buildDetailRow(icon: Icons.work_outline, label: "Rubro", value: data['rubro'] ?? 'No especificado'),
          _buildDetailRow(icon: Icons.location_on_outlined, label: "Dirección", value: data['direccion'] ?? 'No especificado', isMultiline: true),
          _buildDetailRow(icon: Icons.comment_outlined, label: "Observaciones", value: data['observaciones']?.isNotEmpty == true ? data['observaciones'] : 'Sin observaciones.', isMultiline: true),
        ],
      ),
    );
  }

  Widget _buildDetailRow({required IconData icon, required String label, required String value, bool isMultiline = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Row(
        crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.blueGrey.shade400, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value, style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 16, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Pestaña 3: Vista de Lista de Colaboradores ---
class _ColaboradorListTabView extends StatelessWidget {
  final String contratistaId;
  const _ColaboradorListTabView({required this.contratistaId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('contratistas').doc(contratistaId)
          .collection('colaboradores').orderBy('nombreCompleto').snapshots(),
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
                "Aún no hay colaboradores registrados.\n\nPresiona el botón '+' para añadir el primero.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 16, height: 1.5),
              ),
            ),
          );
        }

        final colaboradores = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 80),
          itemCount: colaboradores.length,
          itemBuilder: (_, index) {
            final doc = colaboradores[index];
            final data = doc.data() as Map<String, dynamic>;
            final fotoUrl = data['fotoUrl'] as String?;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: theme.colorScheme.surfaceVariant,
                  backgroundImage: (fotoUrl != null && fotoUrl.isNotEmpty) ? NetworkImage(fotoUrl) : null,
                  child: (fotoUrl == null || fotoUrl.isEmpty) ? const Icon(Icons.person_outline) : null,
                ),
                title: Text(data['nombreCompleto'] ?? 'Sin Nombre', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
                subtitle: Text("DNI: ${data['ci'] ?? 'No especificado'}", style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700])),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () {
                  // ▼▼▼ ¡AQUÍ ESTÁ LA CORRECCIÓN! ▼▼▼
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