// ===============================================================
// 📄 DETALLE DEL INCIDENTE / ACCIDENTE / AMBIENTAL
// Vista profesional para SST Management
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class IncidentDetailView extends StatelessWidget {
  final String incidentId;

  const IncidentDetailView({super.key, required this.incidentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle del Reporte SST"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.push("/incidentes/editar/$incidentId");
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _confirmarEliminar(context),
          ),
        ],
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("incidentes_sst")
            .doc(incidentId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.data!.exists) {
            return const Center(child: Text("El reporte no existe."));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _seccionTitulo("Tipo de Evento"),
              _texto(data["tipo"] ?? "N/A"),

              const SizedBox(height: 20),
              _datosGenerales(data["generales"]),

              if (data["tipo"] == "Accidente")
                _seccionAccidente(data["accidente"], data),

              if (data["tipo"] == "Incidente")
                _seccionIncidente(data["incidente"]),

              if (data["tipo"] == "Ambiental")
                _seccionAmbiental(data["ambiental"]),

              if (data["tipo"] == "Accidente")
                _seccionInvestigacion(data["investigacion"]),

              _seccionMedidasPreventivas(data["medidasPreventivas"]),

              if (data["tipo"] == "Accidente")
                _seccionMedico(data["medico"]),

              _seccionTexto("Observaciones", data["obsCorrectoras"]),
              _seccionTexto("Cierre de acciones", data["cierreAcciones"]),
              _seccionTexto("Lecciones aprendidas", data["leccionesAprendidas"]),

              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  // ===============================================================
  // SECCIONES
  // ===============================================================

  Widget _datosGenerales(Map? generales) {
    if (generales == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccionTitulo("Datos Generales"),

        if ((generales["nombre"] ?? "").isNotEmpty)
          _dato("Nombre", generales["nombre"]),

        if ((generales["edad"] ?? "").isNotEmpty)
          _dato("Edad", generales["edad"]),

        if ((generales["ocupacion"] ?? "").isNotEmpty)
          _dato("Ocupación", generales["ocupacion"]),

        if ((generales["areaDepartamento"] ?? "").isNotEmpty)
          _dato("Área / Departamento", generales["areaDepartamento"]),

        if ((generales["tiempoEmpresa"] ?? "").isNotEmpty)
          _dato("Tiempo en la Empresa", "${generales["tiempoEmpresa"]} años"),

        if ((generales["experienciaCargo"] ?? "").isNotEmpty)
          _dato("Experiencia en el cargo", generales["experienciaCargo"]),

        if (generales["experienciaCargo"] == "SI" &&
            (generales["experienciaAnios"] ?? "").isNotEmpty)
          _dato("Años de experiencia", generales["experienciaAnios"]),

        _dato("Lugar", generales["lugar"]),
        _datoFecha("Fecha del suceso", generales["fecha"]),
      ],
    );
  }

  Widget _seccionAccidente(Map? acc, Map fullData) {
    if (acc == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccionTitulo("Datos del Accidente"),
        _dato("Testigo 1", acc["testigo1"]),
        _dato("Testigo 2", acc["testigo2"]),
        _dato("Estaba en su puesto", acc["enPuesto"]),
        _dato("Trabajo habitual", acc["trabajoHabitual"]),
        _dato("Agente material", acc["agenteMaterial"]),
      ],
    );
  }

  Widget _seccionIncidente(Map? inci) {
    if (inci == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccionTitulo("Datos del Incidente"),
        _dato("Testigo 1", inci["testigo1"]),
        _dato("Testigo 2", inci["testigo2"]),
        _dato("Descripción", inci["descripcion"]),
        _dato("Acciones inmediatas", inci["acciones"]),
      ],
    );
  }

  Widget _seccionAmbiental(Map? amb) {
    if (amb == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccionTitulo("Datos Ambientales"),
        _dato("Sustancia", amb["sustancia"]),
        _dato("Cantidad", amb["cantidad"]),
        _dato("Área afectada", amb["areaAfectada"]),
        _dato("Acciones inmediatas", amb["acciones"]),
      ],
    );
  }

  Widget _seccionInvestigacion(Map? inv) {
    if (inv == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccionTitulo("Investigación"),
        _dato("Personas entrevistadas", inv["entrevistados"]),
        _dato("Descripción", inv["descripcion"]),
        _dato("Causas", inv["causas"]),
        _dato("Árbol de causas", inv["arbol"]),
      ],
    );
  }

  Widget _seccionMedidasPreventivas(List? lista) {
    if (lista == null || lista.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccionTitulo("Medidas Preventivas"),
        for (var m in lista)
          Card(
            child: ListTile(
              title: Text(m["accion"] ?? ""),
              subtitle:
              Text("Resp: ${m["responsable"]} • Plazo: ${m["plazo"]}"),
            ),
          )
      ],
    );
  }

  Widget _seccionMedico(Map? med) {
    if (med == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccionTitulo("Informe Médico"),
        _dato("Descripción de lesión", med["descripcion"]),
        _dato("Grado de lesión", med["grado"]),
        _dato("Parte del cuerpo", med["parteCuerpo"]),
        if ((med["parteCuerpo"] ?? "") == "Otra")
          _dato("Otra parte del cuerpo", med["parteCuerpoOtra"]),
        _dato("Reposo", med["reposo"]),
        if (med["reposo"] == "SI")
          _dato("Días de reposo", med["diasReposo"]),
        _dato("Centro", med["centro"]),
        _dato("Diagnóstico", med["diagnostico"]),
      ],
    );
  }

  Widget _seccionTexto(String titulo, String contenido) {
    if (contenido.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _seccionTitulo(titulo),
        Text(contenido, style: const TextStyle(fontSize: 15)),
        const SizedBox(height: 16),
      ],
    );
  }

  // ===============================================================
  // WIDGETS REUTILIZABLES
  // ===============================================================

  Widget _seccionTitulo(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 14),
      child: Text(
        titulo,
        style: GoogleFonts.montserrat(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _dato(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "$label: ",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextSpan(
              text: value?.toString() ?? "—",
              style: const TextStyle(color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _texto(String t) => Text(t, style: const TextStyle(fontSize: 16));

  Widget _datoFecha(String label, Timestamp? t) {
    if (t == null) return _dato(label, "—");

    final dt = t.toDate();
    final formatted = DateFormat("dd/MM/yyyy HH:mm").format(dt);

    return _dato(label, formatted);
  }

  // ===============================================================
  // ELIMINAR DOCUMENTO
  // ===============================================================

  void _confirmarEliminar(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmar eliminación"),
          content: const Text(
              "¿Deseas eliminar este reporte de SST? Esta acción no se puede revertir."),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child:
              const Text("Eliminar", style: TextStyle(color: Colors.red)),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection("incidentes_sst")
                    .doc(incidentId)
                    .delete();

                if (context.mounted) {
                  Navigator.pop(context); // cerrar diálogo
                  Navigator.pop(context); // salir del detalle
                }
              },
            ),
          ],
        );
      },
    );
  }
}
