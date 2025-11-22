// ===============================================================
// 📅 SELECTOR MENSUAL – Acceso rápido a la planificación
// ===============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sst_management/features/capacitaciones/programa/plan/planificacion_mensual_view.dart';

class SelectorMensualView extends StatelessWidget {
  final int year;

  const SelectorMensualView({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    final meses = [
      "Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
      "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: meses.length,
      itemBuilder: (context, index) {
        final mesNombre = meses[index];
        final mesNumero = index + 1;

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: Text(
                "$mesNumero",
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            title: Text(
              mesNombre,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            subtitle: Text("Planificación para el año $year"),
            trailing: const Icon(Icons.chevron_right_rounded),

            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => PlanificacionMensualView(
                    year: year,
                    mes: mesNumero,
                    mesNombre: mesNombre,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

