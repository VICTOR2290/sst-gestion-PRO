// ===============================================================
// 📊 VISTA – Dashboard del Contratista (VERSIÓN CON CONTEO REAL)
// Autor: Victor Arroyo
// Descripción:
// Muestra datos reales y cuenta los colaboradores de la subcolección
// en tiempo real para garantizar que el número siempre sea exacto.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rxdart/rxdart.dart'; // Necesitarás añadir rxdart a tu pubspec.yaml

class ContratistaDashboardView extends StatelessWidget {
  final String contratistaId;
  final Map<String, dynamic> contratistaData;

  const ContratistaDashboardView({
    super.key,
    required this.contratistaId,
    required this.contratistaData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorPrimario = theme.colorScheme.primary;

    // ===============================================================
    // ✅ SOLUCIÓN: Combinar dos streams para obtener datos y conteo real.
    // ===============================================================
    final contratistaStream = FirebaseFirestore.instance
        .collection('contratistas')
        .doc(contratistaId)
        .snapshots()
        .map((doc) => doc.data() ?? {});

    final colaboradoresCountStream = FirebaseFirestore.instance
        .collection('contratistas')
        .doc(contratistaId)
        .collection('colaboradores')
        .snapshots()
        .map((snapshot) => snapshot.size); // .size es la forma eficiente de contar

    return StreamBuilder<Map<String, dynamic>>(
      // Usamos CombineLatestStream para unir los dos streams
      stream: CombineLatestStream.combine2(
        contratistaStream,
        colaboradoresCountStream,
            (contratistaData, colaboradoresCount) {
          // Creamos un nuevo mapa con los datos del contratista y el conteo real
          return {
            ...contratistaData,
            'personal_real': colaboradoresCount,
          };
        },
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Sin datos de desempeño."));
        }

        final data = snapshot.data!;

        // Usamos los datos reales, con 0 como valor por defecto
        final documentos = (data['documentos'] ?? 0).toDouble();
        final inspecciones = (data['inspecciones'] ?? 0).toDouble();
        final hallazgos = (data['hallazgos'] ?? 0).toDouble();
        final iperCorregidas = (data['iperCorregidas'] ?? 0).toDouble();
        final iperPendientes = (data['iperPendientes'] ?? 0).toDouble();
        // ✅ Usamos el conteo real que hemos obtenido del stream
        final personal = (data['personal_real'] ?? 0).toInt();
        final hallazgosDetectados = (data['hallazgosDetectados'] ?? 0).toDouble();
        final hallazgosResueltos = (data['hallazgosResueltos'] ?? 0).toDouble();

        // El resto de la lógica de cálculo permanece igual
        final promedio = (documentos + inspecciones + hallazgos) / 3;
        final estado = promedio >= 85
            ? 'Excelente'
            : promedio >= 70
            ? 'Aceptable'
            : 'Crítico';
        final iperTotal = iperCorregidas + iperPendientes;
        final iperPorcCorregidas = iperTotal > 0 ? (iperCorregidas / iperTotal) * 100 : 0;

        final colorResuelto = Colors.green.shade600;
        final colorPendiente = Colors.orange.shade600;
        final colorInspecciones = Colors.blue.shade600;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- ENCABEZADO ---
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorPrimario, colorPrimario.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Desempeño SST',
                    style: GoogleFonts.montserrat(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        data['razonSocial'] ?? 'Contratista',
                        style: GoogleFonts.poppins(
                          color: theme.colorScheme.onPrimary.withOpacity(0.9),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.groups_2_outlined, color: theme.colorScheme.onPrimary.withOpacity(0.8), size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '$personal', // ✅ Este número ahora es siempre el real
                              style: GoogleFonts.poppins(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Actualizado: ${DateTime.now().toString().substring(0, 10)}',
                    style: GoogleFonts.poppins(
                      color: theme.colorScheme.onPrimary.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms),

            // ... El resto del código de los gráficos y tarjetas no necesita cambios ...
            const SizedBox(height: 25),
            const _SectionTitle('Acciones IPERC (Corregidas / Pendientes)'),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 1.3,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 45,
                  sections: [
                    PieChartSectionData(
                      value: iperCorregidas,
                      color: colorResuelto,
                      radius: 70,
                      title: '${iperPorcCorregidas.toStringAsFixed(1)}%',
                      titleStyle: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    PieChartSectionData(
                      value: iperPendientes,
                      color: colorPendiente,
                      radius: 70,
                      title: '',
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),

            const SizedBox(height: 20),
            // --- Personal activo ---
            Card(
              color: theme.cardColor,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Icon(Icons.groups_rounded,
                          color: theme.iconTheme.color, size: 30),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal activo',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: theme.textTheme.titleLarge?.color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$personal colaboradores',
                          style: GoogleFonts.poppins(
                            color: theme.textTheme.bodyMedium?.color,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),
            const _SectionTitle('Hallazgos (Detectados / Resueltos)'),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 1.5,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final style = theme.textTheme.bodyMedium?.copyWith(fontSize: 12);
                          String text = switch (value.toInt()) {
                            0 => 'Detectados',
                            1 => 'Resueltos',
                            _ => '',
                          };
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(text, style: style),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [
                      BarChartRodData(toY: hallazgosDetectados, color: colorPendiente, width: 30)
                    ]),
                    BarChartGroupData(x: 1, barRods: [
                      BarChartRodData(toY: hallazgosResueltos, color: colorResuelto, width: 30)
                    ]),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),
            const _SectionTitle('Comparativo de indicadores'),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 1.4,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final style = theme.textTheme.bodyMedium?.copyWith(fontSize: 12);
                          String text = switch (value.toInt()) {
                            0 => 'Docs',
                            1 => 'Insp',
                            2 => 'Hall',
                            _ => '',
                          };
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(text, style: style),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [
                      BarChartRodData(toY: documentos, color: colorResuelto, width: 24)
                    ]),
                    BarChartGroupData(x: 1, barRods: [
                      BarChartRodData(toY: inspecciones, color: colorInspecciones, width: 24)
                    ]),
                    BarChartGroupData(x: 2, barRods: [
                      BarChartRodData(toY: hallazgos, color: colorPendiente, width: 24)
                    ]),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
            Card(
              color: theme.cardColor,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Desempeño Global SST',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: theme.textTheme.titleLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${promedio.toStringAsFixed(1)}%',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                            color: promedio >= 85
                                ? colorResuelto
                                : promedio >= 70
                                ? colorPendiente
                                : Colors.red,
                          ),
                        ),
                        Text(
                          estado,
                          style: GoogleFonts.poppins(
                            color: promedio >= 85
                                ? colorResuelto
                                : promedio >= 70
                                ? colorPendiente
                                : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: promedio / 100,
                        minHeight: 10,
                        color: promedio >= 85
                            ? colorResuelto
                            : promedio >= 70
                            ? colorPendiente
                            : Colors.red,
                        backgroundColor: theme.colorScheme.surface.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Widget auxiliar para los títulos de sección
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.montserrat(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: Theme.of(context).textTheme.titleLarge?.color,
      ),
    ).animate().fadeIn(delay: 300.ms);
  }
}