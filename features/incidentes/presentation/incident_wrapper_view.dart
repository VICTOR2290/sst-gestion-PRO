// ===============================================================
// 📦 VISTA – Wrapper de Gestión de Incidentes
// Autor: Victor Arroyo
// Descripción: Contenedor principal con pestañas para listar,
//              visualizar (dashboard) y registrar incidentes.
// ===============================================================

import 'package:flutter/material.dart';
import 'package:sst_management/features/incidentes/presentation/incident_form_view.dart';

// ▼▼▼ ¡AQUÍ ESTÁ LA CORRECCIÓN! Descomentamos las importaciones ▼▼▼
import 'package:sst_management/features/incidentes/presentation/incident_list_view.dart';
import 'package:sst_management/features/incidentes/presentation/incident_dashboard_view.dart';

class IncidentWrapperView extends StatelessWidget {
  const IncidentWrapperView({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos DefaultTabController para manejar el estado de las pestañas.
    return DefaultTabController(
      length: 3, // El número total de pestañas
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gestión de Incidentes'),
          bottom: const TabBar(
            tabs: [
              Tab(
                text: 'Reportes',
                icon: Icon(Icons.list_alt_rounded),
              ),
              Tab(
                text: 'Dashboard',
                icon: Icon(Icons.bar_chart_rounded),
              ),
              Tab(
                text: 'Nuevo',
                icon: Icon(Icons.add_comment_outlined),
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            // ▼▼▼ ¡SEGUNDA CORRECCIÓN! Reemplazamos los marcadores de posición ▼▼▼

            // Pestaña 1: Lista de Incidentes
            IncidentListView(),

            // Pestaña 2: Dashboard
            IncidentDashboardView(),

            // Pestaña 3: Formulario para un nuevo incidente
            IncidentFormView(),
          ],
        ),
      ),
    );
  }
}