// ===============================================================
// 📋 LISTA DE CAPACITACIONES – FILTRADO POR AÑO Y MES (NUMÉRICOS)
// Compatible 100% con la estructura Firestore actual
// programa_capacitacion/{year}/{mesNumber}/{capacitacion}
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CapacitacionesListView extends StatefulWidget {
  const CapacitacionesListView({super.key});

  @override
  State<CapacitacionesListView> createState() =>
      _CapacitacionesListViewState();
}

class _CapacitacionesListViewState
    extends State<CapacitacionesListView> {

  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  final List<String> mesesVisual = const [
    "Enero",
    "Febrero",
    "Marzo",
    "Abril",
    "Mayo",
    "Junio",
    "Julio",
    "Agosto",
    "Septiembre",
    "Octubre",
    "Noviembre",
    "Diciembre",
  ];

  // ⭐ STREAM usando año + mes NUMÉRICO
  Stream<QuerySnapshot> _streamCapacitaciones() {
    return FirebaseFirestore.instance
        .collection("programa_capacitacion")
        .doc(_selectedYear.toString())
        .collection(_selectedMonth.toString())   // ← CORRECTO
        .orderBy("fecha", descending: false)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Capacitaciones del Mes")),

      body: Column(
        children: [
          // ===========================================================
          // SELECTOR AÑO + MES
          // ===========================================================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // Selector Año
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedYear,
                    decoration: const InputDecoration(
                      labelText: "Año",
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(
                      6,
                          (i) => DateTime.now().year - 3 + i,
                    ).map((year) {
                      return DropdownMenuItem(
                        value: year,
                        child: Text(year.toString()),
                      );
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => _selectedYear = value!),
                  ),
                ),

                const SizedBox(width: 12),

                // Selector Mes
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedMonth,
                    decoration: const InputDecoration(
                      labelText: "Mes",
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(12, (i) => i + 1).map((mes) {
                      return DropdownMenuItem(
                        value: mes,
                        child: Text(mesesVisual[mes - 1]),
                      );
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => _selectedMonth = value!),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // ===========================================================
          // LISTADO DEL MES
          // ===========================================================
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _streamCapacitaciones(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Text("No hay capacitaciones este mes."),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data =
                    docs[index].data() as Map<String, dynamic>;
                    final id = docs[index].id;

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        title: Text(
                          data["nombre"] ?? "Sin título",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          "${data["fecha"] ?? "-"}  •  ${data["lugar"] ?? "-"}",
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),

                        // Al tocar → Detalle del programa
                        onTap: () {
                          context.push(
                            "/programa/${_selectedYear}/${_selectedMonth}/$id",
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ===========================================================
      // BOTÓN + (Crear nueva capacitación para este mes)
      // ===========================================================
      floatingActionButton: FloatingActionButton(
        mini: true,
        child: const Icon(Icons.add_rounded),
        onPressed: () {
          context.push(
            '/capacitaciones/nueva',
            extra: {
              "year": _selectedYear,
              "mes": _selectedMonth,
            },
          );
        },
      ),
    );
  }
}
