// ===============================================================
// 👤 FORMULARIO DE PARTICIPANTES – PREMIUM
// Autor: Victor Arroyo
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class ParticipanteFormView extends StatefulWidget {
  final String capacitacionId;
  final String? participanteId;     // 🔥 Para modo edición (opcional)

  const ParticipanteFormView({
    super.key,
    required this.capacitacionId,
    this.participanteId,
  });

  @override
  State<ParticipanteFormView> createState() => _ParticipanteFormViewState();
}

class _ParticipanteFormViewState extends State<ParticipanteFormView> {
  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _cargoCtrl = TextEditingController();
  final _cedulaCtrl = TextEditingController();
  bool _asistio = false;

  bool _loading = false;

  @override
  void initState() {
    super.initState();

    if (widget.participanteId != null) {
      _cargarDatos();
    }
  }

  // ================================================================
  // 🔥 CARGAR DATOS (SOLO SI ES EDICIÓN)
  // ================================================================
  Future<void> _cargarDatos() async {
    final ref = FirebaseFirestore.instance
        .collection("capacitaciones")
        .doc(widget.capacitacionId)
        .collection("participantes")
        .doc(widget.participanteId);

    final snap = await ref.get();

    if (snap.exists) {
      final data = snap.data()!;
      _nombreCtrl.text = data["nombre"] ?? "";
      _cargoCtrl.text = data["cargo"] ?? "";
      _cedulaCtrl.text = data["cedula"] ?? "";
      _asistio = data["asistio"] ?? false;

      setState(() {});
    }
  }

  // ================================================================
  // 🔥 GUARDAR / EDITAR PARTICIPANTE
  // ================================================================
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final refCap = FirebaseFirestore.instance
        .collection("capacitaciones")
        .doc(widget.capacitacionId)
        .collection("participantes");

    final data = {
      "nombre": _nombreCtrl.text.trim(),
      "cargo": _cargoCtrl.text.trim(),
      "cedula": _cedulaCtrl.text.trim(),
      "asistio": _asistio,
      "lastUpdate": FieldValue.serverTimestamp(),
    };

    try {
      if (widget.participanteId == null) {
        // 🔥 NUEVO
        await refCap.add({
          ...data,
          "creado": FieldValue.serverTimestamp(),
        });
      } else {
        // 🔥 EDICIÓN
        await refCap.doc(widget.participanteId).update(data);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.participanteId == null
              ? "Participante agregado"
              : "Cambios guardados"),
        ),
      );

      context.pop(true); // 🔥 GoRouter OK

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ================================================================
  // UI PREMIUM – NO SE MODIFICÓ NADA VISUAL
  // ================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.participanteId == null
            ? "Nuevo Participante"
            : "Editar Participante"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: "Nombre",
                prefixIcon: Icon(Icons.person),
              ),
              validator: (v) =>
              v == null || v.isEmpty ? "Campo obligatorio" : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _cargoCtrl,
              decoration: const InputDecoration(
                labelText: "Cargo",
                prefixIcon: Icon(Icons.badge),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _cedulaCtrl,
              decoration: const InputDecoration(
                labelText: "Cédula",
                prefixIcon: Icon(Icons.credit_card),
              ),
            ),
            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text("Asistió"),
              value: _asistio,
              onChanged: (v) => setState(() => _asistio = v),
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              icon: _loading
                  ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.save),
              label: Text(
                _loading ? "Guardando..." : "Guardar",
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: _loading ? null : _guardar,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
