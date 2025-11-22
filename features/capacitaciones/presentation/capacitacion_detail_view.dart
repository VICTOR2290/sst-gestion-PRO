import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CapacitacionDetailView extends StatelessWidget {
  final String capacitacionId; // 🔥 NECESARIO PARA EL ROUTER

  const CapacitacionDetailView({
    super.key,
    required this.capacitacionId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle de Capacitación"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // 🔥 Ruta oficial (editar)
              context.push("/capacitaciones/$capacitacionId/editar");
            },
          ),
        ],
      ),

      // 🔥 Cargar datos en tiempo real SIN romper tu UI
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('capacitaciones')
            .doc(capacitacionId)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.data!.exists) {
            return const Center(child: Text("❌ Capacitación no encontrada"));
          }

          final data = snap.data!.data() as Map<String, dynamic>;

          // 🔥 TODO SIGUE IGUAL, SOLO ENVUELTO EN UN COLUMN REAL
          return Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                Text(
                  data['nombre'] ?? 'Sin nombre',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                _item("Fecha", data['fecha']),
                _item("Lugar", data['lugar']),
                _item("Responsable", data['responsable']),
                _item("Dirigido a", data['dirigidoA']),
                _item("Tipo", data['tipo']),
                _item("Estado", data['estado']),
                _item("Contenido", data['contenido']),
                _item("Observaciones", data['observaciones']),

                const SizedBox(height: 25),

                // ============================
                // 🔥 BOTONES OFICIALES
                // ============================

                ElevatedButton.icon(
                  onPressed: () {
                    context.push("/capacitaciones/$capacitacionId/evidencias");
                  },
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text("Evidencias"),
                ),

                const SizedBox(height: 10),

                ElevatedButton.icon(
                  onPressed: () {
                    context.push("/capacitaciones/$capacitacionId/participantes");
                  },
                  icon: const Icon(Icons.people_outline),
                  label: const Text("Participantes"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🔥 NO SE CAMBIA NADA — solo helper para no repetir código
  Widget _item(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(value?.toString() ?? ''),
          ),
        ],
      ),
    );
  }
}
