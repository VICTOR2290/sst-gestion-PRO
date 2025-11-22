// ===============================================================
// 📅 FORM – Crear Año del Programa
// Autor: Victor Arroyo
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProgramaYearFormView extends StatefulWidget {
  const ProgramaYearFormView({super.key});

  @override
  State<ProgramaYearFormView> createState() => _ProgramaYearFormViewState();
}

class _ProgramaYearFormViewState extends State<ProgramaYearFormView> {
  final _formKey = GlobalKey<FormState>();
  final _yearController = TextEditingController();

  bool _isSaving = false;

  Future<void> _saveYear() async {
    if (!_formKey.currentState!.validate()) return;

    final yearText = _yearController.text.trim();
    final int year = int.parse(yearText);

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance
          .collection("programa_capacitacion")
          .doc(year.toString())
          .set({
        "year": year,
        "creado": DateTime.now(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Programa $year creado correctamente 👍")),
        );
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al crear el programa: $e")),
      );
    }

    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Nuevo Programa (Año)",
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                "Registrar un nuevo año del Programa de Capacitación",
                style: GoogleFonts.poppins(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),

              TextFormField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Año (ej: 2025)",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Ingrese un año";
                  if (int.tryParse(value) == null) return "Debe ser un número";
                  if (value.length != 4) return "Debe tener 4 dígitos";
                  return null;
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isSaving ? "Guardando..." : "Guardar",
                    style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
                  ),
                  onPressed: _isSaving ? null : _saveYear,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
