// ===============================================================
// 📈 VISTA – Dashboard de Incidentes
// Autor: Victor Arroyo
// Descripción: Muestra gráficos en tiempo real sobre los tipos
//              de incidentes reportados.
// ===============================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart'; // <--- LIBRERÍA DE GRÁFICOS
import 'package:google_fonts/google_fonts.dart';

class IncidentDashboardView extends StatelessWidget {
  const IncidentDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('incidentes_sst').snapshots(),
      builder: (context, snapshot) {
        // --- Estado de Carga ---
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // --- Estado de Error ---
        if (snapshot.hasError) {
          return Center(child: Text("Error al generar el dashboard: ${snapshot.error}"));
        }

        // --- Procesamiento de Datos ---
        // Aunque no haya datos (docs.isEmpty), el procesamiento es seguro y devolverá 0.
        final incidentesDocs = snapshot.data?.docs ?? [];

        int accidentes = 0;
        int incidentesLeves = 0;
        int ambientales = 0;

        for (var doc in incidentesDocs) {
          final data = doc.data() as Map<String, dynamic>;
          final tipo = data['tipoIncidente'] as String?;
          switch (tipo) {
            case 'Accidente':
              accidentes++;
              break;
            case 'Incidente':
              incidentesLeves++;
              break;
            case 'Ambiental':
              ambientales++;
              break;
          }
        }

        final total = accidentes + incidentesLeves + ambientales;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Text(
              'Distribución de Reportes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Total: $total reportes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // --- Gráfico de Torta ---
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      // Puedes añadir interactividad aquí si lo deseas
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 4, // Espacio entre secciones
                  centerSpaceRadius: 50, // Radio del hueco central
                  sections: _buildChartSections(
                    total: total,
                    accidentes: accidentes,
                    incidentes: incidentesLeves,
                    ambientales: ambientales,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // --- Leyenda del Gráfico ---
            _buildLegend(context),
          ],
        );
      },
    );
  }

  // --- Construye las secciones del gráfico ---
  List<PieChartSectionData> _buildChartSections({
    required int total,
    required int accidentes,
    required int incidentes,
    required int ambientales,
  }) {
    // Si no hay datos, mostramos secciones de igual tamaño pero con valor 0 en el título.
    final bool hasData = total > 0;

    // Lista para almacenar las secciones que se mostrarán
    List<PieChartSectionData> sections = [];

    // Solo añadimos la sección si tiene datos o si no hay datos en total
    if (accidentes > 0 || !hasData) {
      sections.add(PieChartSectionData(
        color: Colors.red.shade400,
        value: accidentes.toDouble(),
        title: '$accidentes',
        radius: 80,
        titleStyle: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      ));
    }
    if (incidentes > 0 || !hasData) {
      sections.add(PieChartSectionData(
        color: Colors.orange.shade500,
        value: incidentes.toDouble(),
        title: '$incidentes',
        radius: 80,
        titleStyle: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      ));
    }
    if (ambientales > 0 || !hasData) {
      sections.add(PieChartSectionData(
        color: Colors.green.shade500,
        value: ambientales.toDouble(),
        title: '$ambientales',
        radius: 80,
        titleStyle: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
      ));
    }

    // Si después de filtrar no queda ninguna sección (porque todos son 0 y hasData es true),
    // creamos una sección por defecto para evitar un error en el gráfico.
    if (sections.isEmpty) {
      return [
        PieChartSectionData(
          color: Colors.grey.shade300,
          value: 1,
          title: '0',
          radius: 80,
          titleStyle: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ];
    }

    return sections;
  }

  // --- Construye la leyenda ---
  Widget _buildLegend(BuildContext context) {
    return const Column(
      children: [
        _LegendItem(color: Colors.red, text: 'Accidentes'),
        SizedBox(height: 8),
        _LegendItem(color: Colors.orange, text: 'Incidentes'),
        SizedBox(height: 8),
        _LegendItem(color: Colors.green, text: 'Ambientales'),
      ],
    );
  }
}

// --- Widget para un item de la leyenda ---
class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;
  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}