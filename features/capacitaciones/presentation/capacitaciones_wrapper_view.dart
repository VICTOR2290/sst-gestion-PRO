// ===============================================================
// 📦 WRAPPER – Gestión de Capacitaciones (Versión PRO Optimizada)
// Tabs con KeepAlive real 🔥
// ===============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// VISTAS
import 'capacitaciones_list_view.dart';
import 'capacitaciones_dashboard_view.dart';
import 'package:sst_management/features/capacitaciones/programa/programa_list_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/evidencias/evidencias_list_view.dart';
import 'package:sst_management/features/capacitaciones/presentation/participantes/participantes_list_view.dart';

class InformesView extends StatelessWidget {
  const InformesView({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("📊 Informes / Reportes (Próximamente)"));
  }
}

// ===============================================================
// KEEP ALIVE WRAPPER
// ===============================================================
class KeepAlive extends StatefulWidget {
  final Widget child;
  const KeepAlive({super.key, required this.child});

  @override
  State<KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

// ===============================================================
// WRAPPER PRINCIPAL
// ===============================================================
class CapacitacionesWrapperView extends StatefulWidget {
  const CapacitacionesWrapperView({super.key});

  @override
  State<CapacitacionesWrapperView> createState() =>
      _CapacitacionesWrapperViewState();
}

class _CapacitacionesWrapperViewState extends State<CapacitacionesWrapperView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ===============================================================
  // TABS (sin const para evitar errores en build dinámicos)
  // ===============================================================
  late final List<Widget> _tabsContent = [
    KeepAlive(child: CapacitacionesListView()), // Tab 0
    KeepAlive(child: CapacitacionesDashboardView()), // Tab 1
    KeepAlive(child: ProgramaListView()), // Tab 2
    const KeepAlive(
      child: Center(child: Text("Selecciona una capacitación para ver sus evidencias")),
    ), // Tab 3
    const KeepAlive(
      child: Center(child: Text("Selecciona una capacitación para ver sus participantes")),
    ), // Tab 4
    const KeepAlive(child: InformesView()), // Tab 5
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ===============================================================
  // Botón flotante dinámico
  // ===============================================================
  Widget? _getFab() {
    switch (_tabController.index) {
      case 0:
        return FloatingActionButton(
          mini: true,
          child: const Icon(Icons.add),
          onPressed: () => context.push('/capacitaciones/nueva'),
        );

      case 2:
        return FloatingActionButton(
          mini: true,
          child: const Icon(Icons.calendar_month_rounded),
          onPressed: () => context.push('/programa'),
        );

      default:
        return null;
    }
  }

  // ===============================================================
  // UI
  // ===============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestión de Capacitaciones"),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.list_alt_rounded), text: "Capacitaciones"),
            Tab(icon: Icon(Icons.bar_chart_rounded), text: "Dashboard"),
            Tab(icon: Icon(Icons.library_books_rounded), text: "Programa"),
            Tab(icon: Icon(Icons.folder_special_outlined), text: "Evidencias"),
            Tab(icon: Icon(Icons.groups_rounded), text: "Participantes"),
            Tab(icon: Icon(Icons.picture_as_pdf_rounded), text: "Informes"),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(), // PRO: Previene bugs visuales
        children: _tabsContent,
      ),

      floatingActionButton: _getFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
