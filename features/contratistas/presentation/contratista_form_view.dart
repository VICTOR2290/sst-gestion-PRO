// ===============================================================
// 🧱 CONTRATISTA FORM VIEW – SST MANAGEMENT (Premium Hybrid Mode)
// Autor: Victor Arroyo
// Descripción:
// Formulario híbrido (offline-first) con sincronización WorkManager,
// guardado local de logo e integración con Firestore.
// ===============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:workmanager/workmanager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sst_management/core/widgets/base_screen.dart';

class ContratistaFormView extends StatefulWidget {
  // El único parámetro que necesitamos es el ID (si estamos editando)
  final String? contratistaId;

  const ContratistaFormView({
    super.key,
    this.contratistaId,
  });

  @override
  State<ContratistaFormView> createState() => _ContratistaFormViewState();
}

class _ContratistaFormViewState extends State<ContratistaFormView> {
  final _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();

  // Controladores
  final _nombreCtrl = TextEditingController();
  final _rucCtrl = TextEditingController();
  final _responsableCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _rubroCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  File? _logoFile;
  String? _logoUrl;
  bool _isLoading = false;
  bool _isDataLoaded = false; // Para controlar la carga inicial
  bool get _isEditing => widget.contratistaId != null;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _rucCtrl.dispose();
    _responsableCtrl.dispose();
    _correoCtrl.dispose();
    _telefonoCtrl.dispose();
    _rubroCtrl.dispose();
    _direccionCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  // Carga los datos en los controladores
  void _cargarDatos(Map<String, dynamic> data) {
    _nombreCtrl.text = data['razonSocial'] ?? '';
    _rucCtrl.text = data['ruc'] ?? '';
    _responsableCtrl.text = data['responsable'] ?? '';
    _correoCtrl.text = data['email'] ?? '';
    _telefonoCtrl.text = data['telefono'] ?? '';
    _rubroCtrl.text = data['rubro'] ?? '';
    _direccionCtrl.text = data['direccion'] ?? '';
    _obsCtrl.text = data['observaciones'] ?? '';
    // Estandarizamos a 'logoUrl'
    _logoUrl = data['logoUrl'];
    _isDataLoaded = true;
  }

  // ===============================================================
  // 📸 Selección y guardado local de logo
  // ===============================================================
  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) setState(() => _logoFile = File(image.path));
  }

  Future<String?> _guardarLogoLocal(File original) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = p.join(dir.path, 'logo_${DateTime.now().millisecondsSinceEpoch}.jpg');
      return (await original.copy(path)).path;
    } catch (e) {
      debugPrint("Error guardando logo local: $e");
      return null;
    }
  }

  // ===============================================================
  // 💾 Guardado híbrido (offline-first)
  // ===============================================================
  Future<void> _guardarContratista() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;
    setState(() => _isLoading = true);

    try {
      String? logoLocal;
      String? logoUrlFinal = _logoUrl;
      String logoEstado = 'no_aplica';

      if (_logoFile != null) {
        logoLocal = await _guardarLogoLocal(_logoFile!);
        if (logoLocal == null) throw Exception('No se pudo guardar el logo.');
        logoEstado = 'pendiente';
        logoUrlFinal = null;
      }

      final data = {
        'razonSocial': _nombreCtrl.text.trim(),
        'razonSocial_lowercase': _nombreCtrl.text.trim().toLowerCase(),
        'ruc': _rucCtrl.text.trim(),
        'responsable': _responsableCtrl.text.trim(),
        'email': _correoCtrl.text.trim(),
        'telefono': _telefonoCtrl.text.trim(),
        'rubro': _rubroCtrl.text.trim(),
        'direccion': _direccionCtrl.text.trim(),
        'observaciones': _obsCtrl.text.trim(),
        'updated_at': FieldValue.serverTimestamp(),
        'logoEstado': logoEstado,
      };
      if (logoUrlFinal != null) data['logoUrl'] = logoUrlFinal;
      if (logoLocal != null) data['logoPathLocal'] = logoLocal;

      String? docId = widget.contratistaId;
      if (_isEditing) {
        await _firestore.collection('contratistas').doc(docId).update(data);
      } else {
        final newDoc = await _firestore.collection('contratistas').add(
          data..['created_at'] = FieldValue.serverTimestamp(),
        );
        docId = newDoc.id;
      }

      if (logoEstado == 'pendiente' && docId != null) {
        Workmanager().registerOneOffTask(
          "sync-contratista-$docId",
          "syncPendingUploads",
          constraints: Constraints(networkType: NetworkType.connected),
          inputData: {'collection': 'contratistas', 'docId': docId},
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ Contratista ${_isEditing ? 'actualizado' : 'creado'}"),
          backgroundColor: Colors.green.shade700,
        ),
      );
      context.pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error: $e"), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ===============================================================
  // 🎨 UI – Estilo corporativo premium (con theme adaptable)
  // ===============================================================
  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: _isEditing ? "Editar Contratista" : "Nuevo Contratista",
      // Usamos un FutureBuilder para cargar los datos si estamos en modo edición
      child: _isEditing
          ? FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: _firestore.collection('contratistas').doc(widget.contratistaId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Error al cargar datos del contratista."));
          }
          // Cargamos los datos solo una vez
          if (!_isDataLoaded) {
            _cargarDatos(snapshot.data!.data()!);
          }
          return _buildForm();
        },
      )
          : _buildForm(), // Si es nuevo, simplemente muestra el formulario
    );
  }

  // Widget que construye el formulario
  Widget _buildForm() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          const SizedBox(height: 8),
          _buildLogoWidget(cs),
          const SizedBox(height: 24),
          _buildInput(_nombreCtrl, "Nombre / Razón Social", icon: Icons.business_rounded),
          _buildInput(_rucCtrl, "RUC", icon: Icons.badge_outlined, keyboardType: TextInputType.number, validator: (v) {
            if (v == null || v.isEmpty) return 'Campo requerido';
            if (int.tryParse(v) == null) return 'Debe ser un número';
            return null;
          }),
          _buildInput(_responsableCtrl, "Responsable", icon: Icons.person_outline),
          _buildInput(_correoCtrl, "Correo electrónico", icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: (v) {
            if (v != null && v.isNotEmpty && !v.contains('@')) {
              return 'Ingrese un correo válido';
            }
            return null;
          }),
          _buildInput(_telefonoCtrl, "Teléfono", icon: Icons.phone_outlined, keyboardType: TextInputType.phone),
          _buildInput(_rubroCtrl, "Rubro / Actividad", icon: Icons.work_outline),
          _buildInput(_direccionCtrl, "Dirección", icon: Icons.location_on_outlined),
          _buildInput(_obsCtrl, "Observaciones", icon: Icons.comment_outlined, maxLines: 3, required: false),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _guardarContratista,
            icon: _isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save_alt_rounded),
            label: Text(
              _isLoading ? "Guardando..." : "Guardar Contratista",
              style: GoogleFonts.montserrat(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.primary,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  // ===============================================================
  // 🧩 Widgets auxiliares (sin cambios)
  // ===============================================================
  Widget _buildInput(TextEditingController c, String label, {int maxLines = 1, TextInputType? keyboardType, IconData? icon, String? Function(String?)? validator, bool required = true}) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator ?? (v) {
          if (required && (v == null || v.isEmpty)) {
            return "Campo requerido";
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon, color: cs.primary) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: cs.primary, width: 1.5), borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: theme.brightness == Brightness.dark ? cs.surfaceVariant.withOpacity(0.3) : cs.surfaceVariant.withOpacity(0.1),
        ),
      ),
    );
  }

  Widget _buildLogoWidget(ColorScheme cs) {
    return Center(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 55,
            backgroundColor: cs.surfaceVariant.withOpacity(0.3),
            backgroundImage: _logoFile != null ? FileImage(_logoFile!) : (_logoUrl != null && _logoUrl!.isNotEmpty) ? NetworkImage(_logoUrl!) as ImageProvider : null,
            child: (_logoFile == null && (_logoUrl == null || _logoUrl!.isEmpty)) ? Icon(Icons.business_center, color: cs.primary, size: 45) : null,
          ),
          GestureDetector(
            onTap: _pickLogo,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle, border: Border.all(color: cs.surface, width: 2)),
              child: Icon(Icons.edit, color: cs.onPrimary, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}