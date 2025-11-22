// ===============================================================
// 📝 FORMULARIO – Crear / Editar Ítem del Programa
// Autor: Victor Arroyo
// Descripción:
// Permite registrar una capacitación dentro del Programa Anual,
// dentro de un mes específico. Soporta modo edición.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProgramaFormView extends StatefulWidget {
  final int year;
  final int mes;
  final String? itemId; // Si viene null → crear nuevo

  const ProgramaFormView({
    super.key,
    required this.year,
    required this.mes,
    this.itemId,
  });

  @override
  State<ProgramaFormView> createState() => _ProgramaFormViewState();
}

class _ProgramaFormViewState extends State<ProgramaFormView> {
  final _formKey = GlobalKey<FormState>();

  final _temaCtrl = TextEditingController();
  final _responsableCtrl = TextEditingController();
  final _fechaCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  String _estado = "Pendiente";
  bool _loading = false;
  bool _loaded = false;

  // =============================================================
  // 📌 Cargar datos si es edición
  // =============================================================
  Future<void> _loadData() async {
    if (widget.itemId == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .doc(widget.year.toString())
        .collection('meses')
        .doc(widget.mes.toString().padLeft(2, '0'))
        .collection('items')
        .doc(widget.itemId)
        .get();

    if (!snap.exists) return;

    final data = snap.data()!;
    _temaCtrl.text = data['tema'] ?? '';
    _responsableCtrl.text = data['responsable'] ?? '';
    _fechaCtrl.text = data['fecha'] ?? '';
    _notasCtrl.text = data['notas'] ?? '';
    _estado = data['estado'] ?? 'Pendiente';

    _loaded = true;
    setState(() {});
  }

  // =============================================================
  // 📌 Guardar
  // =============================================================
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final ref = FirebaseFirestore.instance
        .collection('programa_capacitacion')
        .doc(widget.year.toString())
        .collection('meses')
        .doc(widget.mes.toString().padLeft(2, '0'))
        .collection('items');

    final data = {
      'tema': _temaCtrl.text.trim(),
      'responsable': _responsableCtrl.text.trim(),
      'fecha': _fechaCtrl.text.trim(),
      'notas': _notasCtrl.text.trim(),
      'estado': _estado,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      if (widget.itemId == null) {
        await ref.add({
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await ref.doc(widget.itemId).update(data);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.itemId == null
                ? "Ítem agregado exitosamente"
                : "Cambios guardados",
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // =============================================================
  // 📌 Selector de fecha
  // =============================================================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(widget.year, 1, 1),
      lastDate: DateTime(widget.year + 1, 12, 31),
      initialDate: DateTime.now(),
    );
    if (picked != null) {
      _fechaCtrl.text = "${picked.day}/${picked.month}/${picked.year}";
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    if (!_loaded) {
      _loadData();
    }
  }

  @override
  void dispose() {
    _temaCtrl.dispose();
    _responsableCtrl.dispose();
    _fechaCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.itemId == null
              ? "Nueva Capacitación del Programa"
              : "Editar Capacitación",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _input(
                controller: _temaCtrl,
                label: "Tema / Título",
                icon: Icons.book_outlined,
              ),
              _input(
                controller: _responsableCtrl,
                label: "Responsable",
                icon: Icons.person_outline,
              ),

              TextFormField(
                controller: _fechaCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Fecha programada",
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) =>
                v == null || v.isEmpty ? "Seleccione una fecha" : null,
                onTap: _pickDate,
              ),

              const SizedBox(height: 16),

              // =============================================================
              // 🔥 Estado (Chip Elegante)
              // =============================================================
              Text("Estado", style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),

              Wrap(
                spacing: 12,
                children: [
                  ChoiceChip(
                    label: const Text("Pendiente"),
                    selected: _estado == "Pendiente",
                    onSelected: (_) => setState(() => _estado = "Pendiente"),
                  ),
                  ChoiceChip(
                    label: const Text("Realizada"),
                    selected: _estado == "Realizada",
                    onSelected: (_) => setState(() => _estado = "Realizada"),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _input(
                controller: _notasCtrl,
                label: "Notas / Observaciones",
                icon: Icons.notes_outlined,
                maxLines: 4,
                requiredField: false,
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _loading ? null : _guardar,
                icon: const Icon(Icons.save_alt_rounded),
                label: Text(
                  _loading ? "Guardando..." : "Guardar",
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =============================================================
  // 🔧 Input reutilizable
  // =============================================================
  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool requiredField = true,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: requiredField
            ? (v) => v == null || v.isEmpty ? "Campo obligatorio" : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
