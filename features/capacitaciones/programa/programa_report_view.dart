// ===============================================================
// 📊 REPORTE DEL PROGRAMA DE CAPACITACIÓN – VISTA PREMIUM
// Autor: Victor Arroyo
// Descripción:
// Muestra indicadores, métricas y gráficos del programa anual
// de capacitación, con datos REALES de Firestore.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProgramaReportView extends StatelessWidget {
  final int year;

  const ProgramaReportView({
    super.key,
    required this.year,
  });

  // Stream para obtener todos los items del año
  Stream<QuerySnapshot> _streamItems() {
    return FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .doc(year.toString())
        .collection('meses')
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text("Reporte $year"),
        actions: [
          IconButton(
            onPressed: () {
              // Aquí luego agregamos exportación a PDF/Excel
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Exportación a PDF - Próximamente")),
              );
            },
            icon: const Icon(Icons.picture_as_pdf_rounded),
            tooltip: "Exportar reporte (próximamente)",
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _streamItems(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No existen datos para $year",
                style: GoogleFonts.poppins(color: Colors.grey[600]),
              ),
            );
          }

          final mesesDocs = snap.data!.docs;

          // ==============================
          // 🔢 PROCESAR DATOS
          // ==============================
          int total = 0;
          int realizadas = 0;
          int pendientes = 0;
          final Map<String, int> porResponsable = {};
          final Map<int, int> porMes = {};

          for (var mesDoc in mesesDocs) {
            final items = (mesDoc.data() as Map<String, dynamic>)['items'] as List? ?? [];
            final mesNumero = int.tryParse(mesDoc.id) ?? 0;

            total += items.length;
            porMes[mesNumero] = items.length;

            for (var item in items) {
              final estado = item['estado'] ?? 'Pendiente';
              final responsable = item['responsable'] ?? 'Sin responsable';

              if (estado == 'Realizada') {
                realizadas++;
              } else {
                pendientes++;
              }

              porResponsable[responsable] = (porResponsable[responsable] ?? 0) + 1;
            }
          }

          // ✅ CORRECCIÓN: Convertir explícitamente a double
          final double cumplimiento = total == 0 ? 0.0 : (realizadas / total) * 100;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // =====================================================
              // 🔵 Encabezado principal
              // =====================================================
              Text(
                "Reporte Anual de Capacitación",
                style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: cs.primary),
              ),
              Text(
                "Año $year",
                style: GoogleFonts.poppins(
                    fontSize: 15, color: cs.primary.withOpacity(0.7)),
              ),
              const SizedBox(height: 20),

              // =====================================================
              // 🟢 TARJETA DE INDICADORES
              // =====================================================
              _buildStatsCard(
                context,
                total: total,
                realizadas: realizadas,
                pendientes: pendientes,
                cumplimiento: cumplimiento, // ✅ Ya es double
              ),
              const SizedBox(height: 20),

              // =====================================================
              // 🥧 PIE CHART (Completado vs Pendiente)
              // =====================================================
              if (total > 0) ...[
                Text("Estado general", style: _titleStyle()),
                const SizedBox(height: 10),
                SizedBox(
                  height: 260,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 40,
                      sections: [
                        PieChartSectionData(
                          value: realizadas.toDouble(), // ✅ Convertir a double
                          color: Colors.green.shade600,
                          title: "${realizadas} Realizadas",
                          radius: 70,
                          titleStyle: _chartLabel(),
                        ),
                        PieChartSectionData(
                          value: pendientes.toDouble(), // ✅ Convertir a double
                          color: Colors.orange.shade600,
                          title: "${pendientes} Pendientes",
                          radius: 70,
                          titleStyle: _chartLabel(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],

              // =====================================================
              // 📊 BARRAS – Por responsable
              // =====================================================
              if (porResponsable.isNotEmpty) ...[
                Text("Actividades por Responsable", style: _titleStyle()),
                const SizedBox(height: 10),
                _buildBarChartPorResponsable(porResponsable, cs),
                const SizedBox(height: 30),
              ],

              // =====================================================
              // 📆 BARRAS – Por mes
              // =====================================================
              if (porMes.isNotEmpty) ...[
                Text("Distribución por Mes", style: _titleStyle()),
                const SizedBox(height: 10),
                _buildBarChartPorMes(porMes, cs),
                const SizedBox(height: 30),
              ],
            ],
          );
        },
      ),
    );
  }

  // ===============================================================
  // 🎨 WIDGETS PREMIUM
  // ===============================================================

  Widget _buildStatsCard(
      BuildContext context, {
        required int total,
        required int realizadas,
        required int pendientes,
        required double cumplimiento, // ✅ Ya definido como double
      }) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _stat("Planificadas", total, Icons.calendar_month_rounded),
                _stat("Realizadas", realizadas, Icons.check_circle_rounded,
                    color: Colors.green),
                _stat("Pendientes", pendientes, Icons.pending_actions_rounded,
                    color: Colors.orange),
              ],
            ),
            const SizedBox(height: 20),
            // Barra de progreso
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: cumplimiento / 100,
                minHeight: 12,
                color: Colors.green.shade700,
                backgroundColor: cs.surfaceVariant.withOpacity(0.2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Cumplimiento: ${cumplimiento.toStringAsFixed(1)}%",
              style: GoogleFonts.montserrat(
                  fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, int value, IconData icon, {Color? color}) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color ?? Colors.blueGrey),
        const SizedBox(height: 4),
        Text(
          value.toString(),
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 13),
        ),
      ],
    );
  }

  TextStyle _titleStyle() {
    return GoogleFonts.montserrat(
      fontSize: 17,
      fontWeight: FontWeight.bold,
    );
  }

  TextStyle _chartLabel() {
    return GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    );
  }

  // ===============================================================
  // 📊 Bar chart por responsable
  // ===============================================================

  Widget _buildBarChartPorResponsable(
      Map<String, int> data, ColorScheme cs) {
    final keys = data.keys.toList();

    return SizedBox(
      height: 260,
      child: BarChart(
        BarChartData(
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value < 0 || value >= keys.length) {
                    return const SizedBox();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      keys[value.toInt()],
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(keys.length, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: data[keys[i]]!.toDouble(), // ✅ Convertir a double
                  width: 22,
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // ===============================================================
  // 📆 Bar chart por mes
  // ===============================================================

  Widget _buildBarChartPorMes(Map<int, int> data, ColorScheme cs) {
    final meses = [
      "Ene", "Feb", "Mar", "Abr", "May", "Jun",
      "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"
    ];

    return SizedBox(
      height: 260,
      child: BarChart(
        BarChartData(
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value < 0 || value > 11) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      meses[value.toInt()],
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(12, (i) {
            final v = data[i + 1] ?? 0;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: v.toDouble(), // ✅ Convertir a double
                  width: 18,
                  color: Colors.blue.shade700,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}