// ===============================================================
// 🧭 WRAPPER – Programa de Capacitación
// Autor: Victor Arroyo
// Descripción: Contenedor premium con pestañas Anual / Mensual / Dashboard
// ===============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Vistas del programa
import 'package:sst_management/features/capacitaciones/programa/plan/planificacion_anual_view.dart';
import 'package:sst_management/features/capacitaciones/programa/plan/planificacion_mensual_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_dashboard_view.dart';

class ProgramaCapacitacionWrapperView extends StatefulWidget {
  final int year;
  final int? mes; // Hacer opcional para flexibilidad
  final String? mesNombre; // Hacer opcional

  const ProgramaCapacitacionWrapperView({
    super.key,
    required this.year,
    this.mes,
    this.mesNombre,
  });

  @override
  State<ProgramaCapacitacionWrapperView> createState() =>
      _ProgramaCapacitacionWrapperViewState();
}

class _ProgramaCapacitacionWrapperViewState
    extends State<ProgramaCapacitacionWrapperView> {

  late int _year;
  late int _mes;
  late String _mesNombre;

  final List<String> mesesNombre = const [
    "Enero", "Febrero", "Marzo", "Abril",
    "Mayo", "Junio", "Julio", "Agosto",
    "Septiembre", "Octubre", "Noviembre", "Diciembre"
  ];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _year = widget.year;
    _mes = widget.mes ?? now.month; // Usar el proporcionado o el actual
    _mesNombre = widget.mesNombre ?? mesesNombre[_mes - 1];
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Programa de Capacitación $_year",
            style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: "Anual", icon: Icon(Icons.calendar_month)),
              Tab(text: "Mensual", icon: Icon(Icons.date_range)),
              Tab(text: "Dashboard", icon: Icon(Icons.bar_chart)),
            ],
          ),
        ),

        body: TabBarView(
          children: [
            // TAB 1 — VISTA ANUAL
            PlanificacionAnualView(year: _year),

            // TAB 2 — VISTA MENSUAL
            PlanificacionMensualView(
              mes: _mes,
              mesNombre: _mesNombre,
              year: _year,
            ),

            // TAB 3 — DASHBOARD
            ProgramaDashboardView(year: _year),
          ],
        ),
      ),
    );
  }
}