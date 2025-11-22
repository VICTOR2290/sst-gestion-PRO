import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sst_management/features/iper/views/iper_form_view.dart';

class IperListView extends StatelessWidget {
  const IperListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Análisis IPER'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4CAF50),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const IPERFormView()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('iper')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No hay registros IPER aún.'));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final fecha = data['fecha'] != null
                  ? DateTime.tryParse(data['fecha'])
                  : null;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                    child: const Icon(Icons.health_and_safety_rounded,
                        color: Color(0xFF4CAF50)),
                  ),
                  title: Text(
                    data['actividad'] ?? 'Sin actividad',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Empresa: ${data['empresa'] ?? '-'}'),
                      Text('Peligro: ${data['peligro'] ?? '-'}'),
                      Text('Nivel de riesgo: ${data['nivelRiesgo'] ?? '-'}'),
                      if (fecha != null)
                        Text(
                          'Fecha: ${fecha.day}/${fecha.month}/${fecha.year}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
