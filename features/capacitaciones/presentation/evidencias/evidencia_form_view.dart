// ===============================================================
// 📝 EVIDENCIA FORM VIEW – PREMIUM UPLOAD
// Autor: Victor Arroyo
// Descripción:
// Formulario para subir imágenes, PDF o videos como evidencia
// dentro de una capacitación. Guarda en Storage + Firestore.
// ===============================================================

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';

class EvidenciaFormView extends StatefulWidget {
  final String capacitacionId;

  const EvidenciaFormView({
    super.key,
    required this.capacitacionId,
  });

  @override
  State<EvidenciaFormView> createState() => _EvidenciaFormViewState();
}

class _EvidenciaFormViewState extends State<EvidenciaFormView> {
  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();

  File? _file;
  String? _tipo; // imagen / pdf / video
  bool _subiendo = false;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // SELECCIÓN DE ARCHIVOS
  // ------------------------------------------------------------
  Future<void> _seleccionarArchivo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'jpeg', 'pdf', 'mp4'],
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      _file = File(path);

      // Detectar el tipo
      if (path.endsWith('.pdf')) {
        _tipo = "pdf";
      } else if (path.endsWith('.mp4')) {
        _tipo = "video";
      } else {
        _tipo = "imagen";
      }

      setState(() {});
    }
  }

  // ------------------------------------------------------------
  // SUBIDA A STORAGE + REGISTRO EN FIRESTORE
  // ------------------------------------------------------------
  Future<void> _guardarEvidencia() async {
    if (!_formKey.currentState!.validate()) return;
    if (_file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona un archivo primero")),
      );
      return;
    }

    setState(() => _subiendo = true);

    try {
      final nombre = _nombreCtrl.text.trim();

      // 1) SUBIR ARCHIVO A STORAGE
      final ref = FirebaseStorage.instance.ref().child(
          "capacitaciones/${widget.capacitacionId}/evidencias/${DateTime.now().millisecondsSinceEpoch}_${_file!.path.split('/').last}");

      final upload = await ref.putFile(_file!);
      final url = await upload.ref.getDownloadURL();

      // 2) GUARDAR METADATA EN FIRESTORE
      await FirebaseFirestore.instance
          .collection("capacitaciones")
          .doc(widget.capacitacionId)
          .collection("evidencias")
          .add({
        "nombre": nombre,
        "tipo": _tipo,
        "url": url,
        "creado": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("📁 Evidencia subida correctamente")),
      );

      context.pop();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _subiendo = false);
    }
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nueva Evidencia"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ------------------------------------------------------
              // NOMBRE
              // ------------------------------------------------------
              TextFormField(
                controller: _nombreCtrl,
                decoration: InputDecoration(
                  labelText: "Nombre de la evidencia",
                  prefixIcon: const Icon(Icons.label_important_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) =>
                v == null || v.isEmpty ? "Campo obligatorio" : null,
              ),

              const SizedBox(height: 18),

              // ------------------------------------------------------
              // BOTÓN DE SELECCIÓN
              // ------------------------------------------------------
              ElevatedButton.icon(
                onPressed: _seleccionarArchivo,
                icon: const Icon(Icons.attach_file),
                label: const Text("Seleccionar archivo"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 45),
                ),
              ),

              const SizedBox(height: 12),

              // ------------------------------------------------------
              // PREVIEW DEL ARCHIVO
              // ------------------------------------------------------
              if (_file != null)
                _buildPreview(),

              const SizedBox(height: 24),

              // ------------------------------------------------------
              // BOTÓN GUARDAR
              // ------------------------------------------------------
              ElevatedButton.icon(
                onPressed: _subiendo ? null : _guardarEvidencia,
                icon: _subiendo
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.cloud_upload_outlined),
                label: Text(
                  _subiendo ? "Subiendo..." : "Guardar Evidencia",
                  style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w600, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // PREVIEW INTELIGENTE
  // ------------------------------------------------------------
  Widget _buildPreview() {
    switch (_tipo) {
      case "imagen":
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(_file!, height: 240, fit: BoxFit.cover),
        );

      case "pdf":
        return Container(
          height: 180,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: const [
              Icon(Icons.picture_as_pdf, size: 48, color: Colors.red),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Archivo PDF seleccionado",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        );

      case "video":
        return Container(
          height: 180,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: const [
              Icon(Icons.videocam_rounded, size: 48, color: Colors.blue),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Video MP4 seleccionado",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
