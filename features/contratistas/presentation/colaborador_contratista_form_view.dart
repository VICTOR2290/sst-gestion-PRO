// ===============================================================
// ℹ️ VISTA – Formulario del Colaborador (CORREGIDO)
// Autor: Victor Arroyo
// Descripción: Permite crear o editar la información de un
//              colaborador, incluyendo la gestión de fotos y
//              tareas en segundo plano.
// ===============================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:workmanager/workmanager.dart';
import 'package:sst_management/features/contratistas/models/colaborador_contratista_model.dart' as colaborador_model;
import 'package:google_fonts/google_fonts.dart';

class ColaboradorContratistaFormView extends StatefulWidget {
  final String contratistaId;
  final String? colaboradorId;

  const ColaboradorContratistaFormView({
    super.key,
    required this.contratistaId,
    this.colaboradorId,
  });

  @override
  State<ColaboradorContratistaFormView> createState() => _ColaboradorContratistaFormViewState();
}

class _ColaboradorContratistaFormViewState extends State<ColaboradorContratistaFormView> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool get _isEditing => widget.colaboradorId != null;

  // Controladores de texto
  final _nombreCtrl = TextEditingController();
  final _ciCtrl = TextEditingController();
  final _cargoCtrl = TextEditingController();
  final _tipoSangreCtrl = TextEditingController();
  final _otrosEppCtrl = TextEditingController();
  final Map<String, TextEditingController> _saludDescriptionCtrl = {
    'tratamientoDescripcion': TextEditingController(),
    'medicamentosDescripcion': TextEditingController(),
    'problemaEppDescripcion': TextEditingController(),
    'malestarDescripcion': TextEditingController(),
    'mareosDescripcion': TextEditingController(),
    'limitacionDescripcion': TextEditingController(),
  };

  // Variables de estado
  DateTime? _fechaIngreso;
  String _nivelRiesgo = 'Medio';
  bool _recibioInduccion = false;
  bool _tieneIPS = false;
  File? _fotoFile;
  String? _fotoUrl;

  // Mapas para datos complejos
  final Map<String, bool> _eppSeleccionado = {
    'Casco de seguridad': false,
    'Guantes de seguridad': false,
    'Botas de seguridad': false,
    'Protección auditiva': false,
    'Protección visual': false,
    'Arnés de seguridad': false,
  };
  Map<String, dynamic> _salud = {
    'recibioPoliticas': false,
    'recibioRiesgos': false,
    'enfermedades': <String, bool>{},
  };

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadColaboradorData();
    }
  }

  Future<void> _loadColaboradorData() async {
    setState(() => _isLoading = true);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('contratistas')
          .doc(widget.contratistaId)
          .collection('colaboradores')
          .doc(widget.colaboradorId!)
          .get();

      if (doc.exists && mounted) {
        final c = colaborador_model.Colaborador.fromFirestore(doc);

        setState(() {
          _nombreCtrl.text = c.nombreCompleto;
          _ciCtrl.text = c.ci;
          _cargoCtrl.text = c.cargo;
          _tipoSangreCtrl.text = c.tipoSangre ?? '';
          _otrosEppCtrl.text = c.otrosEpp ?? '';
          _fechaIngreso = c.fechaIngreso;
          _nivelRiesgo = c.nivelRiesgo ?? 'Medio';
          _recibioInduccion = c.recibioInduccion;
          _tieneIPS = c.tieneIPS;
          _fotoUrl = c.fotoUrl;

          // Carga segura de datos de salud
          _salud = Map<String, dynamic>.from(c.saludOcupacional);
          if (_salud['enfermedades'] is! Map) {
            _salud['enfermedades'] = <String, bool>{};
          }

          _saludDescriptionCtrl.forEach((key, ctrl) {
            ctrl.text = _salud[key] ?? '';
          });

          c.epp.forEach((key, value) {
            if (_eppSeleccionado.containsKey(key)) _eppSeleccionado[key] = value;
          });
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al cargar datos: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _ciCtrl.dispose();
    _cargoCtrl.dispose();
    _tipoSangreCtrl.dispose();
    _otrosEppCtrl.dispose();
    _saludDescriptionCtrl.forEach((_, ctrl) => ctrl.dispose());
    super.dispose();
  }

  Future<void> _pickPhoto({bool fromCamera = false}) async {
    if (_isLoading) return;
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 85,
      maxHeight: 900,
      maxWidth: 900,
    );
    if (image != null) setState(() => _fotoFile = File(image.path));
  }

  Future<String?> _guardarFotoLocalmente(File fotoOriginal) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'local_colab_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final newPath = p.join(directory.path, fileName);
      final newFile = await fotoOriginal.copy(newPath);
      return newFile.path;
    } catch (e) {
      debugPrint("Error guardando foto localmente: $e");
      return null;
    }
  }

  Future<void> _guardarColaborador() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;
    setState(() => _isLoading = true);

    try {
      String? fotoPathLocal;
      String fotoEstado = _fotoUrl != null ? 'sincronizado' : 'no_aplica';
      String? fotoUrlFinal = _fotoUrl;

      if (_fotoFile != null) {
        fotoPathLocal = await _guardarFotoLocalmente(_fotoFile!);
        if (fotoPathLocal != null) {
          fotoEstado = 'pendiente';
          fotoUrlFinal = null;
        } else {
          throw Exception('No se pudo guardar la foto en el dispositivo.');
        }
      }

      _saludDescriptionCtrl.forEach((key, ctrl) {
        _salud[key] = ctrl.text;
      });

      final data = <String, dynamic>{
        'nombreCompleto': _nombreCtrl.text.trim(),
        'ci': _ciCtrl.text.trim(),
        'cargo': _cargoCtrl.text.trim(),
        'nivelRiesgo': _nivelRiesgo,
        'fechaIngreso': _fechaIngreso != null ? Timestamp.fromDate(_fechaIngreso!) : null,
        'recibioInduccion': _recibioInduccion,
        'tieneIPS': _tieneIPS,
        'epp': _eppSeleccionado,
        'otrosEpp': _otrosEppCtrl.text.trim(),
        'saludOcupacional': _salud,
        'fotoEstado': fotoEstado,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (fotoUrlFinal != null) data['fotoUrl'] = fotoUrlFinal;
      if (fotoPathLocal != null) data['fotoPathLocal'] = fotoPathLocal;

      final colRef = FirebaseFirestore.instance
          .collection('contratistas')
          .doc(widget.contratistaId)
          .collection('colaboradores');

      if (_isEditing) {
        await colRef.doc(widget.colaboradorId).update(data);
      } else {
        data['createdAt'] = FieldValue.serverTimestamp();
        await colRef.add(data);
      }

      if (fotoEstado == 'pendiente') {
        Workmanager().registerOneOffTask(
          "sync-on-save-${DateTime.now().millisecondsSinceEpoch}",
          "syncPendingUploads",
          constraints: Constraints(networkType: NetworkType.connected),
          backoffPolicy: BackoffPolicy.exponential,
        );
        debugPrint("WorkManager: Tarea de sincronización inmediata registrada.");
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Colaborador guardado')),
      );
      context.pop(true);

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al guardar: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar Colaborador' : 'Nuevo Colaborador')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFotoWidget(),
              const SizedBox(height: 24),
              _sectionTitle('Información Básica'),
              _input(_nombreCtrl, 'Nombre Completo', Icons.person),
              const SizedBox(height: 16),
              _input(_ciCtrl, 'Cédula de Identidad', Icons.badge, keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              _input(_cargoCtrl, 'Cargo / Función', Icons.work_outline),
              const SizedBox(height: 16),
              _dropdownField('Nivel de Riesgo', ['Alto', 'Medio', 'Bajo']),
              const SizedBox(height: 16),
              _input(_tipoSangreCtrl, 'Tipo de Sangre', Icons.water_drop_outlined, esRequerido: false),
              const SizedBox(height: 24),
              _sectionTitle('Gestión SST'),
              _datePicker(),
              const SizedBox(height: 16),
              _switch('¿Tiene IPS?', _tieneIPS, (v) => setState(() => _tieneIPS = v)),
              const SizedBox(height: 24),
              _sectionTitle('Información que recibió el colaborador'),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: colorScheme.surfaceContainerHighest.withOpacity(0.35),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  children: [
                    _buildToggleTile(
                      icon: Icons.school_outlined, label: 'Inducción general de SST',
                      value: _recibioInduccion, onChanged: (v) => setState(() => _recibioInduccion = v),
                    ),
                    _buildToggleTile(
                      icon: Icons.policy_outlined, label: 'Políticas de SST',
                      value: _salud['recibioPoliticas'] ?? false,
                      onChanged: (v) => setState(() => _salud['recibioPoliticas'] = v),
                    ),
                    _buildToggleTile(
                      icon: Icons.warning_amber_outlined, label: 'Riesgos en el área o puesto de trabajo',
                      value: _salud['recibioRiesgos'] ?? false,
                      onChanged: (v) => setState(() => _salud['recibioRiesgos'] = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _sectionTitle('Equipos de Protección Personal'),
              ..._eppSeleccionado.keys.map((key) => CheckboxListTile(
                title: Text(key), value: _eppSeleccionado[key],
                onChanged: (v) => setState(() => _eppSeleccionado[key] = v ?? false),
              )),
              _input(_otrosEppCtrl, 'Otros equipos según su actividad', Icons.construction_outlined, esRequerido: false),
              const SizedBox(height: 24),
              _sectionTitle('Salud Ocupacional'),
              _saludOcupacional(),
              const SizedBox(height: 30),
              _botonGuardar(),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets de la UI ---

  Widget _buildFotoWidget() {
    final colorScheme = Theme.of(context).colorScheme;

    Future<void> elegirFuenteImagen() async {
      await showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        backgroundColor: colorScheme.surface,
        builder: (context) => SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt_outlined, color: colorScheme.primary),
                title: const Text('Tomar foto con cámara'),
                onTap: () { Navigator.pop(context); _pickPhoto(fromCamera: true); },
              ),
              ListTile(
                leading: Icon(Icons.photo_library_outlined, color: colorScheme.primary),
                title: const Text('Seleccionar desde galería'),
                onTap: () { Navigator.pop(context); _pickPhoto(fromCamera: false); },
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 55,
            backgroundColor: colorScheme.surfaceContainerHighest,
            backgroundImage: _fotoFile != null
                ? FileImage(_fotoFile!)
                : (_fotoUrl != null && _fotoUrl!.isNotEmpty)
                ? NetworkImage(_fotoUrl!) as ImageProvider
                : null,
            child: _fotoFile == null && (_fotoUrl == null || _fotoUrl!.isEmpty)
                ? Icon(Icons.person, color: colorScheme.onSurfaceVariant.withOpacity(0.6), size: 60)
                : null,
          ),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.primary, shape: BoxShape.circle,
              boxShadow: [ BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2)) ],
            ),
            child: IconButton(
              icon: const Icon(Icons.camera_alt_rounded, color: Colors.white),
              onPressed: elegirFuenteImagen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold)),
  );

  Widget _input(TextEditingController ctrl, String label, IconData icon, {TextInputType? keyboardType, bool esRequerido = true}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      validator: (v) {
        if (esRequerido && (v == null || v.trim().isEmpty)) return 'Campo requerido';
        return null;
      },
      decoration: InputDecoration(
        labelText: label, prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
    );
  }

  Widget _datePicker() => TextFormField(
    controller: TextEditingController(text: _fechaIngreso == null ? '' : DateFormat('dd/MM/yyyy').format(_fechaIngreso!)),
    readOnly: true,
    onTap: () async {
      final picked = await showDatePicker(
        context: context, initialDate: _fechaIngreso ?? DateTime.now(),
        firstDate: DateTime(2000), lastDate: DateTime.now(),
      );
      if (picked != null) setState(() => _fechaIngreso = picked);
    },
    decoration: InputDecoration(
      labelText: 'Fecha de Ingreso', prefixIcon: const Icon(Icons.calendar_today_outlined),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true,
    ),
  );

  Widget _switch(String label, bool value, Function(bool) onChanged) =>
      SwitchListTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        value: value, onChanged: onChanged,
        activeColor: Theme.of(context).colorScheme.primary,
      );

  Widget _dropdownField(String label, List<String> items) {
    return DropdownButtonFormField<String>(
      value: _nivelRiesgo,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (v) => setState(() => _nivelRiesgo = v ?? 'Medio'),
      decoration: InputDecoration(
        labelText: label, prefixIcon: const Icon(Icons.warning_amber_rounded),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true,
      ),
    );
  }

  Widget _buildToggleTile({required IconData icon, required String label, required bool value, required Function(bool) onChanged}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: InkWell(
        onTap: () => onChanged(!value), borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: colorScheme.surface.withOpacity(0.4),
          ),
          child: Row(
            children: [
              Icon(icon, color: colorScheme.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
              Switch(value: value, activeColor: colorScheme.primary, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }

  Widget _saludOcupacional() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _preguntaBinaria('¿Se encuentra bajo tratamiento médico?', 'tratamiento', 'tratamientoDescripcion'),
        _preguntaBinaria('¿Toma medicamentos de forma permanente?', 'medicamentos', 'medicamentosDescripcion'),
        const SizedBox(height: 10),
        const Text('¿Tiene o ha tenido alguna de estas enfermedades?', style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 0, runSpacing: 0,
          children: [
            'Hipertensión', 'Diabetes', 'Problemas cardíacos', 'Asma o bronquitis', 'Alergias',
            'Problemas de la vista', 'Problemas auditivos', 'Dolores articulares o de espalda',
            'Convulsiones o epilepsia', 'Ninguna de las anteriores',
          ].map((e) => CheckboxListTile(
            title: Text(e), dense: true, contentPadding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact, value: (_salud['enfermedades']?[e] ?? false),
            onChanged: (v) {
              setState(() {
                if (_salud['enfermedades'] is! Map) _salud['enfermedades'] = <String, bool>{};
                (_salud['enfermedades'] as Map<String, bool>)[e] = v ?? false;
              });
            },
          )).toList(),
        ),
        const Divider(height: 24),
        _preguntaBinaria('¿Ha tenido algún problema con el uso de EPP?', 'problemaEpp', 'problemaEppDescripcion'),
        _preguntaBinaria('¿Ha tenido malestar por calor, ruido o polvo?', 'malestar', 'malestarDescripcion'),
        _preguntaBinaria('¿Sufre mareos o vértigo?', 'mareos', 'mareosDescripcion'),
        _preguntaBinaria('¿Tiene alguna limitación física?', 'limitacion', 'limitacionDescripcion'),
      ],
    );
  }

  // ▼▼▼ WIDGET CORREGIDO ▼▼▼
  Widget _preguntaBinaria(String pregunta, String key, String descripcionKey) {
    // Obtiene el valor actual. Puede ser bool, String, o null.
    final dynamic currentValue = _salud[key];
    // Convierte el valor a un booleano para el estado del Radio.
    final bool? groupValue = currentValue is bool ? currentValue : (currentValue == 'Sí' ? true : (currentValue == 'No' ? false : null));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(pregunta, style: const TextStyle(fontWeight: FontWeight.w600)),
        Row(
          children: [
            Radio<bool>(value: true, groupValue: groupValue, onChanged: (v) => setState(() => _salud[key] = v)),
            const Text('Sí'),
            Radio<bool>(value: false, groupValue: groupValue, onChanged: (v) => setState(() => _salud[key] = v)),
            const Text('No'),
          ],
        ),
        // La condición ahora es simplemente 'groupValue == true'
        if (groupValue == true)
          Padding(
            padding: const EdgeInsets.only(left: 12.0, bottom: 8),
            child: TextFormField(
              controller: _saludDescriptionCtrl[descripcionKey],
              decoration: InputDecoration(
                labelText: 'Describa brevemente', filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              maxLines: 2,
            ),
          ),
      ],
    );
  }

  Widget _botonGuardar() {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _guardarColaborador,
        icon: _isLoading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Icon(Icons.save_rounded, color: Colors.white),
        label: Text(_isLoading ? 'Guardando...' : 'Guardar Colaborador', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 3,
        ),
      ),
    );
  }
}