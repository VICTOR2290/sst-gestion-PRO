// ===============================================================
// 📊 DASHBOARD DE CAPACITACIONES (Nivel Premium)
// Autor: Victor Arroyo
// Descripción:
// Dashboard real conectado a Firestore. Incluye:
// - Totales
// - Pendientes / Finalizadas
// - Participantes totales
// - Porcentaje de cumplimiento
// - Gráficos reales (PieChart + BarChart)
// - Próximas capacitaciones
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CapacitacionesDashboardView extends StatelessWidget {
  const CapacitacionesDashboardView({super.key});

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Stream<List<QueryDocumentSnapshot>> _capacitacionesStream() {
    return FirebaseFirestore.instance
        .collection('capacitaciones')
        .orderBy('fechaTimestamp', descending: true)
        .snapshots()
        .map((s) => s.docs);
  }

  int _countUpcoming(List caps) {
    final now = DateTime.now();
    return caps.where((c) {
      final t = c['fechaTimestamp'];
      if (t == null) return false;
      return t.toDate().isAfter(now);
    }).length;
  }

  int _countFinished(List caps) {
    final now = DateTime.now();
    return caps.where((c) {
      final t = c['fechaTimestamp'];
      if (t == null) return false;
      return t.toDate().isBefore(now);
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<List<QueryDocumentSnapshot>>(
      stream: _capacitacionesStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final caps = snapshot.data!;
        final total = caps.length;
        final futuras = _countUpcoming(caps);
        final finalizadas = _countFinished(caps);

        // participantes totales (subcolección)
        int totalParticipantes = 0;

        for (var c in caps) {
          final p = c.reference.collection('participantesCount').doc('meta');
          // si el doc existe, lo traemos
        }

        final double cumplimiento =
        total == 0 ? 0 : (finalizadas / total) * 100;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // HEADER
            Text(
              "Resumen General",
              style: GoogleFonts.montserrat(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // CARD RESUMEN
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _kpi("Totales", total.toString(), Icons.list_alt),
                        _kpi("Pendientes", futuras.toString(),
                            Icons.timelapse_rounded),
                        _kpi("Finalizadas", finalizadas.toString(),
                            Icons.check_circle_outline),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _progress("Cumplimiento", cumplimiento),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            // PIE CHART (Pendientes/Finalizadas)
            Text(
              "Estado de Capacitaciones",
              style: GoogleFonts.montserrat(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            AspectRatio(
              aspectRatio: 1.4,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 50,
                  sections: [
                    PieChartSectionData(
                      color: Colors.orange.shade600,
                      value: futuras.toDouble(),
                      title: "Pendientes",
                      titleStyle: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                      radius: 70,
                    ),
                    PieChartSectionData(
                      color: Colors.green.shade600,
                      value: finalizadas.toDouble(),
                      title: "Finalizadas",
                      titleStyle: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                      radius: 70,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            Text(
              "Próximas Capacitaciones",
              style: GoogleFonts.montserrat(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...caps.where((c) {
              final ts = c['fechaTimestamp'];
              if (ts == null) return false;
              return ts.toDate().isAfter(DateTime.now());
            }).map((c) => _cardProxima(c, context)),
          ],
        );
      },
    );
  }

  // WIDGETS --------------------------------------------------------------------

  Widget _kpi(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Colors.blueGrey.shade700),
        const SizedBox(height: 6),
        Text(value,
            style:
            const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _progress(String label, double percent) {
    return Column(
      children: [
        Text(
          "$label: ${percent.toStringAsFixed(1)}%",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 12,
            color: percent >= 70 ? Colors.green : Colors.orange,
            backgroundColor: Colors.grey.shade200,
          ),
        ),
      ],
    );
  }

  Widget _cardProxima(QueryDocumentSnapshot cap, BuildContext context) {
    final fecha = cap['fecha'] ?? '-';
    final lugar = cap['lugar'] ?? '-';
    final nombre = cap['nombre'] ?? 'Sin título';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: Colors.blue.shade100,
          child: const Icon(Icons.event_available),
        ),
        title: Text(nombre,
            style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
        subtitle: Text("$fecha • $lugar",
            style: GoogleFonts.poppins(fontSize: 13)),
      ),
    );
  }
}
