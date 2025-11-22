// ===============================================================
// 📝 FORMULARIO COMPLETO DE CAPACITACIONES – PRO & ESCALABLE
// Autor: Victor Arroyo
// Integración automática con Programa de Capacitación (Versión Corregida)
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class CapacitacionesFormView extends StatefulWidget {
  final Map<String, dynamic>? extraData;
  final String? capacitacionId;

  const CapacitacionesFormView({
    super.key,
    this.extraData,
    this.capacitacionId,
  });

  @override
  State<CapacitacionesFormView> createState() => _CapacitacionesFormViewState();
}

class _CapacitacionesFormViewState extends State<CapacitacionesFormView> {
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  final _nombreCtrl = TextEditingController();
  final _lugarCtrl = TextEditingController();
  final _fechaCtrl = TextEditingController();
  final _responsableCtrl = TextEditingController();
  final _dirigidoACtrl = TextEditingController();
  final _contenidoCtrl = TextEditingController();
  final _observacionesCtrl = TextEditingController();

  // Variables de estado
  bool _saving = false;
  DateTime? _fechaSeleccionada;
  String _tipoCapacitacion = "Interna";
  final estados = ["Pendiente", "Realizado"];
  String _estado = "Pendiente";

  // Variables para detectar cambios de fecha al editar
  int? _oldYear;
  int? _oldMonth;

  // Inicializar formato de fechas
  Future<void> _initializeDateFormatting() async {
    try {
      await initializeDateFormatting('es_ES');
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    _initializeDateFormatting();

    if (widget.capacitacionId != null) {
      _cargarDatos(widget.capacitacionId!);
    }
  }

  // ---------------------------------------------------------------
  // Cargar datos cuando se edita
  // ---------------------------------------------------------------
  Future<void> _cargarDatos(String id) async {
    final snap = await FirebaseFirestore.instance
        .collection('capacitaciones')
        .doc(id)
        .get();

    if (!snap.exists) return;

    final data = snap.data()!;

    setState(() {
      _nombreCtrl.text = data['nombre'] ?? '';
      _lugarCtrl.text = data['lugar'] ?? '';
      _fechaCtrl.text = data['fecha'] ?? '';
      _responsableCtrl.text = data['responsable'] ?? '';
      _dirigidoACtrl.text = data['dirigidoA'] ?? '';
      _contenidoCtrl.text = data['contenido'] ?? '';
      _observacionesCtrl.text = data['observaciones'] ?? '';

      _tipoCapacitacion = data['tipo'] ?? "Interna";
      _estado = data['estado'] ?? "Pendiente";

      if (data['fechaTimestamp'] != null) {
        _fechaSeleccionada = (data['fechaTimestamp'] as Timestamp).toDate();
        _oldYear = _fechaSeleccionada!.year;
        _oldMonth = _fechaSeleccionada!.month;
      }
    });
  }

  // ---------------------------------------------------------------
  // Selector de fecha
  // ---------------------------------------------------------------
  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      _fechaSeleccionada = picked;
      _fechaCtrl.text = DateFormat('dd/MM/yyyy').format(picked);
      setState(() {});
    }
  }

  // ---------------------------------------------------------------
  // GUARDAR / EDITAR PRINCIPAL
  // ---------------------------------------------------------------
  Future<void> _guardarCapacitacion() async {
    if (!_formKey.currentState!.validate()) return;

    if (_fechaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Seleccione una fecha válida")),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      final fecha = _fechaSeleccionada!;
      final year = fecha.year;
      final mes = fecha.month;

      // Datos completos para la colección 'capacitaciones'
      final data = {
        'nombre': _nombreCtrl.text.trim(),
        'lugar': _lugarCtrl.text.trim(),
        'fecha': _fechaCtrl.text.trim(),
        'fechaTimestamp': Timestamp.fromDate(fecha),
        'year': year,
        'mes': mes,
        'tipo': _tipoCapacitacion,
        'estado': _estado,
        'responsable': _responsableCtrl.text.trim(),
        'dirigidoA': _dirigidoACtrl.text.trim(),
        'contenido': _contenidoCtrl.text.trim(),
        'observaciones': _observacionesCtrl.text.trim(),
        'usuario': user?.email ?? 'anónimo',
        'lastUpdate': FieldValue.serverTimestamp(),
      };

      // --- CREAR ---
      if (widget.capacitacionId == null) {
        final doc = await FirebaseFirestore.instance
            .collection('capacitaciones')
            .add({
          ...data,
          'creado': FieldValue.serverTimestamp(),
        });

        // Agregar al programa usando el ID generado
        await _agregarAlPrograma(doc.id, year, mes);
      }
      // --- EDITAR ---
      else {
        await FirebaseFirestore.instance
            .collection('capacitaciones')
            .doc(widget.capacitacionId)
            .update(data);

        // Actualizar en el programa
        await _actualizarPrograma(widget.capacitacionId!, year, mes);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.capacitacionId == null
              ? "✅ Capacitación creada"
              : "✅ Cambios guardados"),
        ),
      );

      context.pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: $e")),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  // ==================================================================
  // ✅ 1) _agregarAlPrograma() — CORREGIDO
  // ==================================================================
  Future<void> _agregarAlPrograma(String capId, int year, int mes) async {
    final mesNombre = DateFormat('MMMM', 'es_ES').format(
      DateTime(year, mes),
    ).toLowerCase();

    await FirebaseFirestore.instance
        .collection("programa_capacitacion")
        .doc(year.toString())
        .collection(mesNombre)
        .doc(capId) // Usamos el ID de la capacitación como ID del documento
        .set({
      "titulo": _nombreCtrl.text,
      "capacitacionId": capId,
      "estado": _estado,
      "fecha": Timestamp.fromDate(_fechaSeleccionada!),
      // Agregamos campos extra útiles para la vista rápida
      "lugar": _lugarCtrl.text,
      "tipo": _tipoCapacitacion,
    });
  }

  // ==================================================================
  // ✅ 2) _actualizarPrograma() — CORREGIDO + PRO
  // ==================================================================
  Future<void> _actualizarPrograma(
      String capId, int newYear, int newMonth) async {

    final newMesNombre = DateFormat('MMMM', 'es_ES')
        .format(DateTime(newYear, newMonth))
        .toLowerCase();

    // Si es una edición antigua sin datos previos de fecha, tratamos como nuevo
    if (_oldYear == null || _oldMonth == null) {
      await _agregarAlPrograma(capId, newYear, newMonth);
      return;
    }

    final oldMesNombre = DateFormat('MMMM', 'es_ES')
        .format(DateTime(_oldYear!, _oldMonth!))
        .toLowerCase();

    // Si cambió año o mes → mover (borrar del viejo y crear en el nuevo)
    if (_oldYear != newYear || _oldMonth != newMonth) {
      await _eliminarDePrograma(capId, _oldYear!, oldMesNombre);
      await _agregarAlPrograma(capId, newYear, newMonth);
      return;
    }

    // Si no cambió → actualizar datos en el mismo lugar
    await FirebaseFirestore.instance
        .collection("programa_capacitacion")
        .doc(newYear.toString())
        .collection(newMesNombre)
        .doc(capId)
        .update({
      "titulo": _nombreCtrl.text,
      "estado": _estado,
      "fecha": Timestamp.fromDate(_fechaSeleccionada!),
      "lugar": _lugarCtrl.text,
      "tipo": _tipoCapacitacion,
    });
  }

  // ==================================================================
  // ✅ 3) _eliminarDePrograma() — CORREGIDO
  // ==================================================================
  Future<void> _eliminarDePrograma(String capId, int year, String mesNombre) async {
    final ref = FirebaseFirestore.instance
        .collection("programa_capacitacion")
        .doc(year.toString())
        .collection(mesNombre)
        .doc(capId);

    final snap = await ref.get();
    if (snap.exists) {
      await ref.delete();
    }
  }

  // ---------------------------------------------------------------
  // UI (VISTA)
  // ---------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.capacitacionId == null
            ? "Nueva Capacitación"
            : "Editar Capacitación"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _input(_nombreCtrl, "Nombre de la capacitación", Icons.school),
            _input(_lugarCtrl, "Lugar", Icons.place),

            GestureDetector(
              onTap: _seleccionarFecha,
              child: AbsorbPointer(
                child: _input(_fechaCtrl, "Fecha", Icons.calendar_today),
              ),
            ),

            _input(_responsableCtrl, "Responsable", Icons.person_outline),
            _input(_dirigidoACtrl, "Dirigido a", Icons.groups_2),
            _input(_contenidoCtrl, "Contenido", Icons.text_snippet, maxLines: 3),
            _input(
                _observacionesCtrl, "Observaciones", Icons.comment, maxLines: 2),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _tipoCapacitacion,
              items: ["Interna", "Externa"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _tipoCapacitacion = v!),
              decoration: const InputDecoration(
                labelText: "Tipo de capacitación",
                prefixIcon: Icon(Icons.category_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _estado,
              items: estados
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _estado = v!),
              decoration: const InputDecoration(
                labelText: "Estado",
                prefixIcon: Icon(Icons.flag_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _saving ? null : _guardarCapacitacion,
              icon: _saving
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _saving ? "Guardando..." : "Guardar",
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // INPUT REUSABLE
  // ---------------------------------------------------------------
  Widget _input(
      TextEditingController c,
      String label,
      IconData icon, {
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        validator: (v) =>
        v == null || v.isEmpty ? "Campo obligatorio" : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
    );
  }
}