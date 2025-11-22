// ===============================================================
// 🧭 APP ROUTER – SST Management (GoRouter Config)
// ===============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ====================== AUTH ======================
import 'package:sst_management/features/auth/presentation/splash_screen.dart';
import 'package:sst_management/features/auth/presentation/login_screen.dart';

// ====================== HOME ======================
import 'package:sst_management/features/home/presentation/home_screen.dart';
import 'package:sst_management/features/profile/presentation/profile_screen.dart';

// ====================== CONTRATISTAS ======================
import 'package:sst_management/features/contratistas/presentation/contratista_list_view.dart';
import 'package:sst_management/features/contratistas/presentation/contratista_form_view.dart';
import 'package:sst_management/features/contratistas/presentation/contratista_detail_view.dart';
import 'package:sst_management/features/contratistas/presentation/colaborador_contratista_form_view.dart';

// ====================== CAPACITACIONES ======================
import 'package:sst_management/features/capacitaciones/presentation/capacitaciones_wrapper_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/capacitaciones_list_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/capacitaciones_form_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/capacitacion_detail_view.dart';

// ====================== EVIDENCIAS ======================
import 'package:sst_management/features/capacitaciones/presentation/evidencias/evidencias_list_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/evidencias/evidencia_form_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/evidencias/evidencia_detail_view.dart';

// ====================== PARTICIPANTES ======================
import 'package:sst_management/features/capacitaciones/presentation/participantes/participantes_list_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/participantes/participante_form_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/participantes/participante_detail_view.dart';

// ====================== PROGRAMA ======================
import 'package:sst_management/features/capacitaciones/programa/programa_list_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_year_form_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_wrapper_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_months_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_dashboard_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_report_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_detail_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_form_view.dart';

// ====================== PLANIFICACIÓN ======================
import 'package:sst_management/features/capacitaciones/programa/plan/planificacion_anual_view.dart';
import 'package:sst_management/features/capacitaciones/programa/plan/planificacion_mensual_view.dart';
import 'package:sst_management/features/capacitaciones/programa/plan/selector_mensual_view.dart';

// ====================== INCIDENTES ======================
import 'package:sst_management/features/incidentes/presentation/incident_wrapper_view.dart';
import 'package:sst_management/features/incidentes/presentation/incident_detail_view.dart';

// ====================== IPER ======================
import 'package:sst_management/features/iper/views/iper_screen.dart';
import 'package:sst_management/features/iper/views/iper_list_view.dart';
import 'package:sst_management/features/iper/views/iper_form_view.dart';
import 'package:sst_management/features/iper/views/iper_files_view.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',

  routes: [

    // ======================================================
    // AUTH
    // ======================================================
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),

    // ======================================================
    // HOME
    // ======================================================
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/perfil', builder: (_, __) => const ProfileScreen()),

    // ======================================================
    // CONTRATISTAS
    // ======================================================
    GoRoute(path: '/contratistas', builder: (_, __) => const ContratistaListView()),
    GoRoute(path: '/contratistas/nuevo', builder: (_, __) => const ContratistaFormView()),

    GoRoute(
      path: '/contratistas/:id',
      builder: (_, st) => ContratistaDetailView(
        contratistaId: st.pathParameters['id']!,
      ),
    ),

    GoRoute(
      path: '/contratistas/:id/colaboradores/nuevo',
      builder: (_, st) => ColaboradorContratistaFormView(
        contratistaId: st.pathParameters['id']!,
      ),
    ),

    // ======================================================
    // CAPACITACIONES
    // ======================================================
    GoRoute(path: '/capacitaciones', builder: (_, __) => const CapacitacionesWrapperView()),
    GoRoute(path: '/capacitaciones/lista', builder: (_, __) => const CapacitacionesListView()),
    GoRoute(path: '/capacitaciones/nueva', builder: (_, __) => const CapacitacionesFormView()),

    GoRoute(
      path: '/capacitaciones/:id',
      builder: (_, st) => CapacitacionDetailView(
        capacitacionId: st.pathParameters['id']!,
      ),
    ),

    // ======================================================
    // EVIDENCIAS
    // ======================================================
    GoRoute(
      path: '/capacitaciones/:id/evidencias',
      builder: (_, st) => EvidenciasListView(
        capacitacionId: st.pathParameters['id']!,
      ),
    ),

    GoRoute(
      path: '/capacitaciones/:id/evidencias/nueva',
      builder: (_, st) => EvidenciaFormView(
        capacitacionId: st.pathParameters['id']!,
      ),
    ),

    GoRoute(
      path: '/capacitaciones/:id/evidencias/:eid',
      builder: (_, st) => EvidenciaDetailView(
        capacitacionId: st.pathParameters['id']!,
        evidenciaId: st.pathParameters['eid']!,
      ),
    ),

    // ======================================================
    // PARTICIPANTES
    // ======================================================
    GoRoute(
      path: '/capacitaciones/:id/participantes',
      builder: (_, st) => ParticipantesListView(
        capacitacionId: st.pathParameters['id']!,
      ),
    ),

    GoRoute(
      path: '/capacitaciones/:id/participantes/nuevo',
      builder: (_, st) => ParticipanteFormView(
        capacitacionId: st.pathParameters['id']!,
      ),
    ),

    GoRoute(
      path: '/capacitaciones/:id/participantes/:pid',
      builder: (_, st) => ParticipanteDetailView(
        capacitacionId: st.pathParameters['id']!,
        participanteId: st.pathParameters['pid']!,
      ),
    ),

    // ======================================================
    // PROGRAMA
    // ======================================================
    GoRoute(path: '/programa', builder: (_, __) => const ProgramaListView()),
    GoRoute(path: '/programa/nuevo', builder: (_, __) => const ProgramaYearFormView()),

    GoRoute(
      path: '/programa/year/:year',
      builder: (_, st) => ProgramaCapacitacionWrapperView(
        year: int.parse(st.pathParameters['year']!),
      ),
    ),

    GoRoute(
      path: '/programa/year/:year/months',
      builder: (_, st) => ProgramaMonthsView(
        year: int.parse(st.pathParameters['year']!),
      ),
    ),

    GoRoute(
      path: '/programa/year/:year/dashboard',
      builder: (_, st) => ProgramaDashboardView(
        year: int.parse(st.pathParameters['year']!),
      ),
    ),

    GoRoute(
      path: '/programa/year/:year/report',
      builder: (_, st) => ProgramaReportView(
        year: int.parse(st.pathParameters['year']!),
      ),
    ),

    GoRoute(
      path: '/programa/year/:year/:mes/nuevo',
      builder: (_, st) => ProgramaFormView(
        year: int.parse(st.pathParameters['year']!),
        mes: int.parse(st.pathParameters['mes']!),
      ),
    ),

    GoRoute(
      path: '/programa/year/:year/:mes/:itemId',
      builder: (_, st) => ProgramaDetailView(
        year: int.parse(st.pathParameters['year']!),
        mes: int.parse(st.pathParameters['mes']!),
        itemId: st.pathParameters['itemId']!,
      ),
    ),

    // ======================================================
    // PLANIFICACIONES
    // ======================================================
    GoRoute(
      path: '/planificacion/anual/:year',
      builder: (_, st) => PlanificacionAnualView(
        year: int.parse(st.pathParameters['year']!),
      ),
    ),

    GoRoute(
      path: '/planificacion/mensual/:year/:mes',
      builder: (_, st) => PlanificacionMensualView(
        year: int.parse(st.pathParameters['year']!),
        mes: int.parse(st.pathParameters['mes']!),
        mesNombre: _mesNombre(int.parse(st.pathParameters['mes']!)),
      ),
    ),

    GoRoute(
      path: '/planificacion/selector/:year',
      builder: (_, st) => SelectorMensualView(
        year: int.parse(st.pathParameters['year']!),
      ),
    ),

    // ======================================================
    // INCIDENTES
    // ======================================================
    GoRoute(path: '/incidentes', builder: (_, __) => const IncidentWrapperView()),
    GoRoute(
      path: '/incidentes/:id',
      builder: (_, st) => IncidentDetailView(
        incidentId: st.pathParameters['id']!,
      ),
    ),

    // ======================================================
    // IPER
    // ======================================================
    GoRoute(path: '/iper', builder: (_, __) => const IperScreen()),
    GoRoute(path: '/iper/lista', builder: (_, __) => const IperListView()),
    GoRoute(path: '/iper/form', builder: (_, __) => const IPERFormView()),
    GoRoute(path: '/iper/files', builder: (_, __) => const IperFilesView()),
  ],

  errorBuilder: (_, state) => Scaffold(
    appBar: AppBar(title: const Text("Error")),
    body: Center(child: Text("404 – Página no encontrada: ${state.uri}")),
  ),
);

// ================= Helper =================
String _mesNombre(int mes) {
  const meses = [
    "Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
    "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"
  ];
  return meses[mes - 1];
}
