// ==========================================================
// 📋 IPER FORM VIEW – SST Gestión Pro+ (VERSIÓN MEJORADA)
// ==========================================================
import 'package:sst_management/features/iper/views/iper_files_view.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:signature/signature.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart' as xls;

import 'package:go_router/go_router.dart';
// ==========================================================
// 🎯 MODELOS DE DATOS
// ==========================================================
class ProcesoModel {
  final TextEditingController nombreCtrl;
  final TextEditingController peligroCtrl;
  final TextEditingController riesgoCtrl;
  final TextEditingController controlCtrl;
  String tipoTarea;
  String agente;
  String nivel;
  Color color;
  Map<String, dynamic>? accion;
  bool expandido;

  ProcesoModel({
    required this.nombreCtrl,
    required this.peligroCtrl,
    required this.riesgoCtrl,
    required this.controlCtrl,
    this.tipoTarea = 'Rutina',
    this.agente = 'Físicos',
    this.nivel = '',
    this.color = Colors.grey,
    this.accion,
    this.expandido = true,
  });
}

class FirmaModel {
  final TextEditingController nombreCtrl;
  final TextEditingController cinCtrl;
  final SignatureController firmaCtrl;
  bool expandido;

  FirmaModel({
    required this.nombreCtrl,
    required this.cinCtrl,
    required this.firmaCtrl,
    this.expandido = true,
  });
}

// ==========================================================
// 🛠️ SERVICIOS ESPECIALIZADOS
// ==========================================================
class IPERService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> guardarIPER(Map<String, dynamic> data) async {
    try {
      await _firestore.collection('iper').add({
        ...data,
        'fecha_guardado': DateTime.now().toIso8601String(),
        'estado': 'completado',
        'version': '2.0',
      });
    } catch (e) {
      throw Exception('Error al guardar IPER: $e');
    }
  }

  Future<List<Map<String, dynamic>>> obtenerHistorial() async {
    try {
      final querySnapshot = await _firestore
          .collection('iper')
          .orderBy('fecha_guardado', descending: true)
          .limit(50)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {...data, 'id': doc.id};
      }).toList();
    } catch (e) {
      throw Exception('Error al obtener historial: $e');
    }
  }
}

class PDFGeneratorService {
  static final baseColor = PdfColor.fromInt(0xFF4CAF50);
  static final grisClaro = PdfColor.fromInt(0xFFFAFAFA);
  static final grisBorde = PdfColor.fromInt(0xFFE0E0E0);

  Future<File> generarPDF(Map<String, dynamic> data) async {
    final pdf = pw.Document();

    // Obtener firmas en bytes
    final firmasBytes = <Uint8List>[];
    for (var firma in data['firmas']) {
      final bytes = await firma['firmaCtrl'].toPngBytes();
      if (bytes != null) firmasBytes.add(bytes);
    }

    final firmaResponsable = await data['firma_responsable'].toPngBytes();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) => [
          _buildCabeceraPDF(data),
          _buildDatosGeneralesPDF(data),
          _buildProcesosPDF(data['procesos']),
          _buildFirmasPDF(data['firmas'], firmasBytes, firmaResponsable),
        ],
      ),
    );

    return await _guardarArchivoPDF(pdf, data);
  }

  pw.Widget _buildCabeceraPDF(Map<String, dynamic> data) {
    return pw.Container(
      color: grisClaro,
      padding: const pw.EdgeInsets.all(12),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('ANÁLISIS IPER - SST GESTIÓN PRO+',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: baseColor,
                  )),
              pw.SizedBox(height: 4),
              pw.Text('Identificación de Peligros y Evaluación de Riesgos',
                  style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Text(DateFormat('dd/MM/yyyy').format(DateTime.now()),
              style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  pw.Widget _buildDatosGeneralesPDF(Map<String, dynamic> data) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Table(
        border: pw.TableBorder.all(color: grisBorde, width: 0.5),
        columnWidths: const {
          0: pw.FlexColumnWidth(1),
          1: pw.FlexColumnWidth(1),
        },
        children: [
          _filaTablaPDF('Empresa', data['empresa']),
          _filaTablaPDF('Actividad', data['actividad']),
          _filaTablaPDF('Centro de Trabajo', data['centro_trabajo']),
          _filaTablaPDF('Fecha', DateFormat('dd/MM/yyyy').format(data['fecha'])),
          _filaTablaPDF('Tipo', data['tipo']),
          _filaTablaPDF('Área/Puesto', data['puesto_area']),
          _filaTablaPDF('Secciones Afectadas', data['secciones']),
          _filaTablaPDF('Trabajadores', data['trabajadores']),
        ],
      ),
    );
  }

  pw.TableRow _filaTablaPDF(String titulo, String? valor) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: pw.EdgeInsets.all(6), // ❌ QUITA EL 'const'
          child: pw.Text(
            '$titulo:',
            style: pw.TextStyle( // ❌ QUITA EL 'const'
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Padding(
          padding: pw.EdgeInsets.all(6), // ❌ QUITA EL 'const'
          child: pw.Text(
            valor ?? '',
            style: pw.TextStyle(fontSize: 9), // ❌ QUITA EL 'const'
          ),
        ),
      ],
    );
  }
  pw.Widget _buildProcesosPDF(List<dynamic> procesos) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 15),
      child: pw.Column(
        children: [
          pw.Text('PROCESOS Y EVALUACIÓN DE RIESGOS',
              style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: baseColor,
                  fontSize: 12)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: grisBorde),
            columnWidths: const {
              0: pw.FlexColumnWidth(2),
              1: pw.FlexColumnWidth(2),
              2: pw.FlexColumnWidth(2),
              3: pw.FlexColumnWidth(1),
              4: pw.FlexColumnWidth(1),
              5: pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: baseColor),
                children: [
                  _celdaCabeceraPDF('Proceso'),
                  _celdaCabeceraPDF('Peligro'),
                  _celdaCabeceraPDF('Riesgo'),
                  _celdaCabeceraPDF('Agente'),
                  _celdaCabeceraPDF('Nivel'),
                  _celdaCabeceraPDF('Control'),
                ],
              ),
              for (var proceso in procesos)
                pw.TableRow(
                  children: [
                    _celdaDatoPDF(proceso['nombre']),
                    _celdaDatoPDF(proceso['peligro']),
                    _celdaDatoPDF(proceso['riesgo']),
                    _celdaDatoPDF(proceso['agente']),
                    _celdaDatoPDF(proceso['nivel']),
                    _celdaDatoPDF(proceso['control']),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Container _celdaCabeceraPDF(String texto) {
    return pw.Container(
      padding: pw.EdgeInsets.all(6), // ❌ QUITA EL 'const'
      child: pw.Text(texto,
          style: pw.TextStyle( // ❌ QUITA EL 'const'
              fontSize: 8,
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold)),
    );
  }
  pw.Container _celdaDatoPDF(String texto) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(texto.isEmpty ? '—' : texto,
          style: const pw.TextStyle(fontSize: 7)),
    );
  }

  pw.Widget _buildFirmasPDF(List<dynamic> firmas, List<Uint8List> firmasBytes,
      Uint8List? firmaResponsable) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 15),
      child: pw.Column(
        children: [
          pw.Text('FIRMAS DE INVOLUCRADOS',
              style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: baseColor,
                  fontSize: 12)),
          pw.SizedBox(height: 8),
          ...List.generate(firmas.length, (index) {
            final firma = firmas[index];
            final bytes = index < firmasBytes.length ? firmasBytes[index] : null;
            return pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(firma['nombre'],
                        style: const pw.TextStyle(fontSize: 9)),
                    pw.Text('C.I.: ${firma['cin']}',
                        style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
                if (bytes != null)
                  pw.Container(
                    width: 80,
                    height: 40,
                    child: pw.Image(pw.MemoryImage(bytes)),
                  )
                else
                  pw.Text('[Sin firma]', style: const pw.TextStyle(fontSize: 8)),
              ],
            );
          }),
          pw.SizedBox(height: 12),
          pw.Text('RESPONSABLE DEL ÁREA / SERVICIO',
              style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: baseColor,
                  fontSize: 10)),
          if (firmaResponsable != null)
            pw.Container(
              width: 80,
              height: 40,
              margin: const pw.EdgeInsets.only(top: 4),
              child: pw.Image(pw.MemoryImage(firmaResponsable)),
            )
          else
            pw.Text('[Sin firma]',
                style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
    );
  }

  Future<File> _guardarArchivoPDF(
      pw.Document pdf, Map<String, dynamic> data) async {
    final directory = await getApplicationDocumentsDirectory();
    final downloadDir = Directory('${directory.path}/Download');
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }

    final safeEmpresa = data['empresa'].isNotEmpty
        ? data['empresa'].replaceAll(' ', '_')
        : 'N-A';
    final safeCentro = data['centro_trabajo'].isNotEmpty
        ? data['centro_trabajo'].replaceAll(' ', '_')
        : 'N-A';
    final fechaStr = DateFormat('dd-MM-yyyy_HHmm').format(DateTime.now());

    final filePath =
        '${downloadDir.path}/IPER_${safeEmpresa}_${safeCentro}_$fechaStr.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    return file;
  }
}
// services/excel_generator_service_robusto.dart
class ExcelGeneratorService {
  Future<File> generarExcel(Map<String, dynamic> data) async {
    try {
      print('📊 Iniciando generación de Excel...');

      // Cargar plantilla
      final ByteData bytes = await rootBundle.load('assets/plantillas/FORMULARIO_IPER.xlsx');
      final excel = xls.Excel.decodeBytes(bytes.buffer.asUint8List());

      // Verificar que la hoja existe
      final sheet = excel.tables['IPER'];
      if (sheet == null) {
        throw Exception('No se encontró la hoja "IPER" en la plantilla');
      }

      print('✅ Plantilla cargada correctamente');

      // Llenar datos
      _llenarDatosGenerales(sheet, data);
      _llenarProcesos(sheet, data['procesos'] ?? []);
      _llenarFirmas(sheet, data['firmas'] ?? []);

      print('✅ Datos insertados en Excel');

      return await _guardarArchivoExcel(excel, data);
    } catch (e) {
      print('❌ Error en generarExcel: $e');
      throw Exception('Error al generar Excel: $e');
    }
  }

  void _llenarDatosGenerales(xls.Sheet sheet, Map<String, dynamic> data) {
    try {
      _setCellValueSafe(sheet, "D4", data['empresa']);
      _setCellValueSafe(sheet, "D5", data['centro_trabajo']);
      _setCellValueSafe(sheet, "D6", data['puesto_area']);
      _setCellValueSafe(sheet, "H4", data['actividad']);
      _setCellValueSafe(sheet, "H5", data['secciones']);
      _setCellValueSafe(sheet, "H6", data['trabajadores']);

      String fechaStr = '';
      if (data['fecha'] is DateTime) {
        fechaStr = DateFormat('ddMMyyyy').format(data['fecha']);
      } else if (data['fecha'] != null) {
        fechaStr = DateFormat('ddMMyyyy').format(DateTime.parse(data['fecha']));
      }

      _setCellValueSafe(sheet, "L5", "IPER-$fechaStr");

      print('✅ Datos generales insertados');
    } catch (e) {
      print('❌ Error en _llenarDatosGenerales: $e');
      rethrow;
    }
  }

  void _llenarProcesos(xls.Sheet sheet, List<dynamic> procesos) {
    try {
      int fila = 9;

      for (var p in procesos) {
        _setCellValueSafe(sheet, "C$fila", p['nombre']);
        _setCellValueSafe(sheet, "D$fila", p['tipo_tarea']);
        _setCellValueSafe(sheet, "E$fila", p['agente']);
        _setCellValueSafe(sheet, "F$fila", p['peligro']);
        _setCellValueSafe(sheet, "G$fila", p['riesgo']);
        _setCellValueSafe(sheet, "H$fila", p['control']);
        _setCellValueSafe(sheet, "J$fila", p['nivel']);

        if (p['accion'] != null) {
          _setCellValueSafe(sheet, "I$fila", p['accion']['prioridad']);
          _setCellValueSafe(sheet, "L$fila", p['accion']['accion']);
        }

        fila++;
      }

      print('✅ ${procesos.length} procesos insertados');
    } catch (e) {
      print('❌ Error en _llenarProcesos: $e');
      rethrow;
    }
  }

  void _llenarFirmas(xls.Sheet sheet, List<dynamic> firmas) {
    try {
      int filaFirma = 22;

      for (var f in firmas) {
        _setCellValueSafe(sheet, "G$filaFirma", f['nombre']);
        _setCellValueSafe(sheet, "H$filaFirma", f['cin']);
        _setCellValueSafe(sheet, "J$filaFirma", "[Firma Digital]");
        _setCellValueSafe(sheet, "L$filaFirma", DateFormat('dd/MM/yyyy').format(DateTime.now()));
        filaFirma++;
      }

      print('✅ ${firmas.length} firmas insertadas');
    } catch (e) {
      print('❌ Error en _llenarFirmas: $e');
      rethrow;
    }
  }

  void _setCellValueSafe(xls.Sheet sheet, String cellAddress, dynamic value) {
    try {
      final cellIndex = xls.CellIndex.indexByString(cellAddress);
      final cell = sheet.cell(cellIndex);

      // Convertir valor a string seguro
      final safeValue = value?.toString() ?? '';
      cell.value = safeValue;

    } catch (e) {
      print('⚠️ Error asignando celda $cellAddress: $e');
      // Continuar sin interrumpir el flujo
    }
  }

  Future<File> _guardarArchivoExcel(xls.Excel excel, Map<String, dynamic> data) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final downloadDir = Directory('${directory.path}/Download');

      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      final safeEmpresa = (data['empresa'] ?? 'N-A').toString().replaceAll(RegExp(r'[^\w]'), '_');
      final safeCentro = (data['centro_trabajo'] ?? 'N-A').toString().replaceAll(RegExp(r'[^\w]'), '_');
      final fechaStr = DateFormat('dd-MM-yyyy_HHmm').format(DateTime.now());

      final filePath = '${downloadDir.path}/IPER_${safeEmpresa}_${safeCentro}_$fechaStr.xlsx';
      final file = File(filePath);

      final excelBytes = excel.save();
      if (excelBytes == null) {
        throw Exception('No se pudieron generar los bytes del Excel');
      }

      await file.writeAsBytes(excelBytes);
      print('💾 Excel guardado en: $filePath');

      return file;
    } catch (e) {
      print('❌ Error en _guardarArchivoExcel: $e');
      throw Exception('Error al guardar archivo: $e');
    }
  }
}

// ==========================================================
// 🎯 CONTROLADOR PRINCIPAL MEJORADO
// ==========================================================
class IPERFormController extends ChangeNotifier {
  final IPERService _iperService = IPERService();
  final PDFGeneratorService _pdfService = PDFGeneratorService();
  final ExcelGeneratorService _excelService = ExcelGeneratorService();

  FormState _estado = FormState.idle;
  String _mensajeError = '';
  double _progreso = 0.0;

  FormState get estado => _estado;
  String get mensajeError => _mensajeError;
  double get progreso => _progreso;

  Future<void> guardarIPER(Map<String, dynamic> data) async {
    _actualizarEstado(FormState.loading, 0.3);
    try {
      await _iperService.guardarIPER(data);
      _actualizarEstado(FormState.success, 1.0);
    } catch (e) {
      _actualizarEstado(FormState.error, 0.0, e.toString());
    }
  }

  Future<File> generarPDF(Map<String, dynamic> data) async {
    _actualizarEstado(FormState.loading, 0.6);
    try {
      final file = await _pdfService.generarPDF(data);
      _actualizarEstado(FormState.success, 1.0);
      return file;
    } catch (e) {
      _actualizarEstado(FormState.error, 0.0, e.toString());
      rethrow;
    }
  }

  Future<File> generarExcel(Map<String, dynamic> data) async {
    _actualizarEstado(FormState.loading, 0.8);
    try {
      final file = await _excelService.generarExcel(data);
      _actualizarEstado(FormState.success, 1.0);
      return file;
    } catch (e) {
      _actualizarEstado(FormState.error, 0.0, e.toString());
      rethrow;
    }
  }

  void _actualizarEstado(FormState nuevoEstado, double progreso,
      [String error = '']) {
    _estado = nuevoEstado;
    _progreso = progreso;
    _mensajeError = error;
    notifyListeners();
  }

  void resetEstado() {
    _estado = FormState.idle;
    _mensajeError = '';
    _progreso = 0.0;
    notifyListeners();
  }
}

enum FormState { idle, loading, success, error }

// ==========================================================
// 🧩 WIDGET PRINCIPAL MEJORADO
// ==========================================================
class IPERFormView extends StatefulWidget {
  const IPERFormView({super.key});

  @override
  State<IPERFormView> createState() => _IPERFormViewState();
}

class _IPERFormViewState extends State<IPERFormView> {
  // ==========================================================
  // 🎯 CONTROLADORES Y ESTADO
  // ==========================================================
  final _formKey = GlobalKey<FormFieldState>();
  final _pageController = PageController();
  final _iperController = IPERFormController();

  final empresaCtrl = TextEditingController();
  final actividadCtrl = TextEditingController();
  final centroCtrl = TextEditingController();
  final puestoAreaCtrl = TextEditingController();
  final seccionesCtrl = TextEditingController();
  final trabajadoresCtrl = TextEditingController();

  String tipo = "Área";
  DateTime fecha = DateTime.now();
  int _pasoActual = 0;

  final List<ProcesoModel> procesos = [];
  final List<FirmaModel> firmas = [];

  final SignatureController responsableFirmaCtrl = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  final ImagePicker _picker = ImagePicker();
  final List<String> agentes = [
    'Físicos', 'Químicos', 'Biológicos', 'Ergonómicos',
    'Mecánicos', 'Eléctricos', 'Psicosociales', 'Ambientales', 'Seguridad'
  ];

  // ==========================================================
  // 🎯 LISTENERS Y DISPOSE
  // ==========================================================
  @override
  void initState() {
    super.initState();
    _iperController.addListener(_onControllerChange);
  }

  @override
  void dispose() {
    _iperController.removeListener(_onControllerChange);
    _iperController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onControllerChange() {
    if (_iperController.estado == FormState.success) {
      _mostrarSnackBar('Operación completada correctamente', Colors.green);
    } else if (_iperController.estado == FormState.error) {
      _mostrarSnackBar(_iperController.mensajeError, Colors.red);
    }
    setState(() {});
  }

  // ==========================================================
  // 🎯 MÉTODOS PRINCIPALES MEJORADOS
  // ==========================================================
  void _agregarProceso() {
    setState(() {
      procesos.add(ProcesoModel(
        nombreCtrl: TextEditingController(),
        peligroCtrl: TextEditingController(),
        riesgoCtrl: TextEditingController(),
        controlCtrl: TextEditingController(),
      ));
    });
  }

  void _agregarFirma() {
    setState(() {
      firmas.add(FirmaModel(
        nombreCtrl: TextEditingController(),
        cinCtrl: TextEditingController(),
        firmaCtrl: SignatureController(
          penStrokeWidth: 2,
          penColor: Colors.black,
          exportBackgroundColor: Colors.white,
        ),
      ));
    });
  }

  void _eliminarProceso(int index) {
    setState(() {
      procesos.removeAt(index);
    });
  }

  void _eliminarFirma(int index) {
    setState(() {
      firmas.removeAt(index);
    });
  }

  Map<String, dynamic> _obtenerDatosFormulario() {
    return {
      'empresa': empresaCtrl.text,
      'actividad': actividadCtrl.text,
      'centro_trabajo': centroCtrl.text,
      'tipo': tipo,
      'puesto_area': puestoAreaCtrl.text,
      'fecha': fecha,
      'secciones': seccionesCtrl.text,
      'trabajadores': trabajadoresCtrl.text,
      'procesos': procesos.map((p) => {
        'nombre': p.nombreCtrl.text,
        'peligro': p.peligroCtrl.text,
        'riesgo': p.riesgoCtrl.text,
        'control': p.controlCtrl.text,
        'tipo_tarea': p.tipoTarea,
        'agente': p.agente,
        'nivel': p.nivel,
        'accion': p.accion,
      }).toList(),
      'firmas': firmas.map((f) => {
        'nombre': f.nombreCtrl.text,
        'cin': f.cinCtrl.text,
        'firmaCtrl': f.firmaCtrl,
      }).toList(),
      'firma_responsable': responsableFirmaCtrl,
    };
  }

  Future<void> _guardarIPER() async {
    if (!_validarFormulario()) return;

    await _iperController.guardarIPER(_obtenerDatosFormulario());
  }

  Future<void> _generarPDF() async {
    if (!_validarFormulario()) return;

    try {
      final file = await _iperController.generarPDF(_obtenerDatosFormulario());
      _mostrarSnackBar('PDF generado: ${file.path}', Colors.green);
    } catch (e) {
      _mostrarSnackBar('Error al generar PDF: $e', Colors.red);
    }
  }

  Future<void> _generarExcel() async {
    if (!_validarFormulario()) return;

    try {
      final file = await _iperController.generarExcel(_obtenerDatosFormulario());
      _mostrarSnackBar('Excel generado: ${file.path}', Colors.green);
    } catch (e) {
      _mostrarSnackBar('Error al generar Excel: $e', Colors.red);
    }
  }

  bool _validarFormulario() {
    if (empresaCtrl.text.isEmpty || centroCtrl.text.isEmpty) {
      _mostrarSnackBar('Complete los campos obligatorios', Colors.orange);
      return false;
    }
    if (procesos.isEmpty) {
      _mostrarSnackBar('Agregue al menos un proceso', Colors.orange);
      return false;
    }
    return true;
  }

  void _mostrarSnackBar(String mensaje, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ==========================================================
  // 🎯 INTERFAZ PRINCIPAL MEJORADA
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Formulario IPER - SST Gestión Pro+',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: 'Ver archivos generados',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IperFilesView()),
              );
            },
          ),
          if (_iperController.estado == FormState.loading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  value: _iperController.progreso,
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // 🔹 INDICADOR DE PROGRESO
          _buildProgressIndicator(),

          // 🔹 INDICADOR DE PASOS
          _buildStepIndicator(),

          // 🔹 FORMULARIO PRINCIPAL
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildPasoDatosGenerales(),
                _buildPasoProcesos(),
                _buildPasoFirmas(),
                _buildPasoRevision(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // 🎯 COMPONENTES DE INTERFAZ MEJORADOS
  // ==========================================================
  Widget _buildProgressIndicator() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: _iperController.estado == FormState.loading ? 4 : 0,
      child: LinearProgressIndicator(
        value: _iperController.progreso,
        backgroundColor: Colors.grey.shade300,
        valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF4CAF50)),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final List<String> pasos = ['Datos', 'Procesos', 'Firmas', 'Revisión'];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(pasos.length, (index) {
          final bool activo = index == _pasoActual;
          final bool completado = index < _pasoActual;

          return GestureDetector(
            onTap: () => _cambiarPaso(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: activo
                        ? const Color(0xFF4CAF50)
                        : completado
                        ? Colors.green.shade300
                        : Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    completado ? Icons.check : Icons.circle,
                    size: 16,
                    color: activo || completado ? Colors.white : Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pasos[index],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: activo ? FontWeight.bold : FontWeight.normal,
                    color: activo ? const Color(0xFF4CAF50) : Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _cambiarPaso(int nuevoPaso) {
    if (nuevoPaso >= 0 && nuevoPaso <= 3) {
      setState(() => _pasoActual = nuevoPaso);
      _pageController.animateToPage(
        nuevoPaso,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _siguientePaso() {
    if (_pasoActual < 3) {
      _cambiarPaso(_pasoActual + 1);
    }
  }

  void _pasoAnterior() {
    if (_pasoActual > 0) {
      _cambiarPaso(_pasoActual - 1);
    }
  }

  // ==========================================================
  // 🎯 PANTALLAS DE CADA PASO
  // ==========================================================
  Widget _buildPasoDatosGenerales() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildCabecera(),
            const SizedBox(height: 20),
            _buildBotonesNavegacion(),
          ],
        ),
      ),
    );
  }

  Widget _buildPasoProcesos() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildProcesos(),
          const SizedBox(height: 20),
          _buildBotonesNavegacion(),
        ],
      ),
    );
  }

  Widget _buildPasoFirmas() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildFirmas(),
          const SizedBox(height: 20),
          _buildBotonesNavegacion(),
        ],
      ),
    );
  }

  Widget _buildPasoRevision() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildResumen(),
          const SizedBox(height: 20),
          _buildBotonesFinales(),
        ],
      ),
    );
  }

  Widget _buildBotonesNavegacion() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (_pasoActual > 0)
          ElevatedButton.icon(
            onPressed: _pasoAnterior,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Atrás'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade300,
              foregroundColor: Colors.grey.shade800,
            ),
          ),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: _siguientePaso,
          icon: const Icon(Icons.arrow_forward),
          label: Text(_pasoActual == 2 ? 'Revisar' : 'Siguiente'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // 🎯 COMPONENTES REUTILIZABLES (MANTENIDOS DEL CÓDIGO ORIGINAL)
  // ==========================================================
  Widget _buildCabecera() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Datos Generales',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF4CAF50))),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _inputValidado(
                  empresaCtrl,
                  'Empresa Ejecutora *',
                  obligatorio: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _inputValidado(actividadCtrl, 'Actividad Principal'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _inputValidado(
                  centroCtrl,
                  'Centro de Trabajo *',
                  obligatorio: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: fecha,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => fecha = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha de Evaluación',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(DateFormat('dd/MM/yyyy').format(fecha)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Radio<String>(
                value: 'Puesto',
                groupValue: tipo,
                onChanged: (v) => setState(() => tipo = v!),
                activeColor: const Color(0xFF4CAF50),
              ),
              const Text('Puesto Específico'),
              Radio<String>(
                value: 'Área',
                groupValue: tipo,
                onChanged: (v) => setState(() => tipo = v!),
                activeColor: const Color(0xFF4CAF50),
              ),
              const Text('Área de Trabajo'),
              const SizedBox(width: 12),
              Expanded(
                child: _inputValidado(puestoAreaCtrl, 'Puesto/Área Analizada'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _inputValidado(seccionesCtrl, 'Secciones Afectadas'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _inputValidado(
                  trabajadoresCtrl,
                  'N° de Trabajadores',
                  soloNumeros: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProcesos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Análisis de Procesos y Riesgos',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF4CAF50),
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Color(0xFF4CAF50)),
                  onPressed: _agregarProceso,
                  tooltip: 'Agregar nuevo proceso',
                ),
                if (procesos.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.delete_sweep, color: Colors.red),
                    onPressed: () => _mostrarDialogoEliminarTodosProcesos(),
                    tooltip: 'Eliminar todos los procesos',
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Procesos registrados: ${procesos.length}',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 12),
        if (procesos.isEmpty)
          _buildPlaceholder(
            'No hay procesos registrados',
            'Presione el botón + para agregar el primer proceso',
            Icons.assignment_add,
          )
        else
          ...List.generate(procesos.length, (index) {
            return _buildProcesoCard(procesos[index], index);
          }),
      ],
    );
  }

  Widget _buildProcesoCard(ProcesoModel proceso, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        initiallyExpanded: proceso.expandido,
        leading: IconButton(
          icon: const Icon(Icons.delete, color: Colors.redAccent),
          onPressed: () => _eliminarProceso(index),
          tooltip: 'Eliminar proceso',
        ),
        title: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: proceso.color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black26),
              ),
            ),
            Expanded(
              child: Text(
                proceso.nombreCtrl.text.isEmpty
                    ? 'Proceso ${index + 1}'
                    : proceso.nombreCtrl.text,
                style: const TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (proceso.accion != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getColorPrioridad(proceso.accion!['prioridad']),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  proceso.accion!['prioridad'] ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: proceso.nivel.isNotEmpty
            ? Text('Nivel de riesgo: ${proceso.nivel}')
            : null,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildContenidoProceso(proceso),
          ),
        ],
      ),
    );
  }

  Widget _buildContenidoProceso(ProcesoModel proceso) {
    return Column(
      children: [
        _inputValidado(proceso.nombreCtrl, 'Proceso / Paso de la Tarea *',
            obligatorio: true),
        const SizedBox(height: 12),
        const Text('Tipo de Tarea:',
            style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _radioTarea(proceso, 'Rutina'),
            _radioTarea(proceso, 'No Rut.'),
            _radioTarea(proceso, 'Emerg.'),
          ],
        ),
        const SizedBox(height: 12),
        _inputValidado(proceso.peligroCtrl, 'Peligro identificado *',
            obligatorio: true, maxLines: 2),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Agente de Riesgo *',
            border: OutlineInputBorder(),
          ),
          value: proceso.agente,
          items: agentes
              .map((a) => DropdownMenuItem(value: a, child: Text(a)))
              .toList(),
          onChanged: (v) => setState(() => proceso.agente = v!),
        ),
        const SizedBox(height: 12),
        _inputValidado(proceso.riesgoCtrl, 'Riesgos asociados *',
            obligatorio: true, maxLines: 3),
        const SizedBox(height: 16),
        const Text(
          'Matriz de Evaluación de Riesgo',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        _matrizRiesgo(proceso),
        const SizedBox(height: 16),
        _inputValidado(proceso.controlCtrl, 'Medidas de Control *',
            obligatorio: true, maxLines: 3),
        const SizedBox(height: 16),
        if (proceso.accion != null) _buildAccionCorrectivaCard(proceso),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: () => setState(() => proceso.expandido = false),
            icon: const Icon(Icons.save, size: 16),
            label: const Text('Guardar Proceso'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccionCorrectivaCard(ProcesoModel proceso) {
    final accion = proceso.accion!;
    return Card(
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.assignment, color: Colors.orange),
                const SizedBox(width: 8),
                const Text(
                  'Acción Correctiva',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getColorPrioridad(accion['prioridad']),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    accion['prioridad'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Acción: ${accion['accion']}'),
            Text('Responsable: ${accion['responsable']}'),
            if (accion['fecha_limite'] != null)
              Text('Fecha límite: ${DateFormat('dd/MM/yyyy').format(accion['fecha_limite'])}'),
            if (accion['estado'] != null)
              Text('Estado: ${accion['estado']}'),
          ],
        ),
      ),
    );
  }

  Color _getColorPrioridad(String prioridad) {
    switch (prioridad) {
      case 'Alta':
        return Colors.red;
      case 'Media':
        return Colors.orange;
      case 'Baja':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _matrizRiesgo(ProcesoModel proceso) {
    final niveles = [
      ['Trivial', 'Tolerable', 'Moderado'],
      ['Tolerable', 'Moderado', 'Importante'],
      ['Moderado', 'Importante', 'Intolerable']
    ];
    final colores = [
      [Colors.green, Colors.green.shade700, Colors.yellow],
      [Colors.green.shade700, Colors.yellow, Colors.orange],
      [Colors.yellow, Colors.orange, Colors.red],
    ];

    return Column(
      children: List.generate(3, (i) {
        return Row(
          children: List.generate(3, (j) {
            final nivel = niveles[i][j];
            final color = colores[i][j];
            final seleccionado = proceso.nivel == nivel;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    proceso.nivel = nivel;
                    proceso.color = color;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.all(2),
                  height: 40,
                  decoration: BoxDecoration(
                    color: seleccionado ? color : color.withOpacity(0.5),
                    border: Border.all(
                      color: seleccionado ? Colors.black : Colors.black12,
                      width: seleccionado ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      nivel,
                      style: TextStyle(
                        color: seleccionado ? Colors.white : Colors.black,
                        fontWeight: seleccionado
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }

  Widget _buildFirmas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Registro de Firmas',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF4CAF50),
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Color(0xFF4CAF50)),
                  onPressed: _agregarFirma,
                  tooltip: 'Agregar nueva firma',
                ),
                if (firmas.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.delete_sweep, color: Colors.red),
                    onPressed: () => _mostrarDialogoEliminarTodasFirmas(),
                    tooltip: 'Eliminar todas las firmas',
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Firmas registradas: ${firmas.length}',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 12),
        if (firmas.isEmpty)
          _buildPlaceholder(
            'No hay firmas registradas',
            'Presione el botón + para agregar la primera firma',
            Icons.people_alt,
          )
        else
          ...List.generate(firmas.length, (index) {
            return _buildFirmaCard(firmas[index], index);
          }),
        const SizedBox(height: 20),
        _buildFirmaResponsable(),
      ],
    );
  }

  Widget _buildFirmaCard(FirmaModel firma, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        initiallyExpanded: firma.expandido,
        leading: IconButton(
          icon: const Icon(Icons.delete, color: Colors.redAccent),
          onPressed: () => _eliminarFirma(index),
          tooltip: 'Eliminar firma',
        ),
        title: Text(
          firma.nombreCtrl.text.isEmpty
              ? 'Colaborador ${index + 1}'
              : firma.nombreCtrl.text,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: firma.cinCtrl.text.isNotEmpty
            ? Text('C.I.: ${firma.cinCtrl.text}')
            : null,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _inputValidado(firma.nombreCtrl, 'Nombre completo *',
                    obligatorio: true),
                const SizedBox(height: 12),
                _inputValidado(firma.cinCtrl, 'Número de cédula *',
                    obligatorio: true, soloNumeros: true),
                const SizedBox(height: 16),
                const Text(
                  'Firma digital:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Signature(controller: firma.firmaCtrl),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: firma.firmaCtrl.clear,
                        icon: const Icon(Icons.clear),
                        label: const Text('Limpiar firma'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => setState(() => firma.expandido = false),
                        icon: const Icon(Icons.save),
                        label: const Text('Guardar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFirmaResponsable() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Responsable del Área / Servicio',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF4CAF50),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Nombre del Responsable:'),
            const SizedBox(height: 8),
            _inputValidado(TextEditingController(), 'Ej: Ing. de Seguridad'),
            const SizedBox(height: 16),
            const Text(
              'Firma digital del responsable:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Signature(controller: responsableFirmaCtrl),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: responsableFirmaCtrl.clear,
              icon: const Icon(Icons.clear),
              label: const Text('Limpiar firma'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumen() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Resumen del Análisis IPER',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Color(0xFF4CAF50),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Datos Generales',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                _itemResumen('Empresa', empresaCtrl.text),
                _itemResumen('Centro de Trabajo', centroCtrl.text),
                _itemResumen('Actividad', actividadCtrl.text),
                _itemResumen('Fecha', DateFormat('dd/MM/yyyy').format(fecha)),
                _itemResumen('Tipo', tipo),
                _itemResumen('Área/Puesto', puestoAreaCtrl.text),
                _itemResumen('Secciones', seccionesCtrl.text),
                _itemResumen('Trabajadores', trabajadoresCtrl.text),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Procesos Analizados',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Text('Total de procesos: ${procesos.length}'),
                const SizedBox(height: 8),
                if (procesos.isNotEmpty)
                  ...procesos.map((p) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: p.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(child: Text(p.nombreCtrl.text)),
                        if (p.accion != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getColorPrioridad(
                                  p.accion!['prioridad']),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              p.accion!['prioridad'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ))
                else
                  const Text('No hay procesos registrados',
                      style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Firmas Registradas',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Text('Total de firmas: ${firmas.length}'),
                const SizedBox(height: 8),
                if (firmas.isNotEmpty)
                  ...firmas.map((f) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                        '${f.nombreCtrl.text} - C.I.: ${f.cinCtrl.text}'),
                  ))
                else
                  const Text('No hay firmas registradas',
                      style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _itemResumen(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text('$titulo:',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(valor.isEmpty ? '—' : valor)),
        ],
      ),
    );
  }

  Widget _buildBotonesFinales() {
    return Column(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _guardarIPER,
              icon: const Icon(Icons.save),
              label: const Text('Guardar en Base de Datos'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _generarPDF,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Generar PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF44336),
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _generarExcel,
              icon: const Icon(Icons.table_chart),
              label: const Text('Generar Excel'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _cambiarPaso(0),
              icon: const Icon(Icons.edit),
              label: const Text('Modificar Datos'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_iperController.estado == FormState.loading)
          Column(
            children: [
              CircularProgressIndicator(
                value: _iperController.progreso,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF4CAF50)),
              ),
              const SizedBox(height: 8),
              Text(
                'Procesando... ${(_iperController.progreso * 100).toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildPlaceholder(String titulo, String subtitulo, IconData icono) {
    return Container(
      padding: const EdgeInsets.all(32),
      margin: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icono, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            titulo,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitulo,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _inputValidado(
      TextEditingController ctrl,
      String label, {
        bool obligatorio = false,
        int maxLines = 1,
        bool soloNumeros = false,
      }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: soloNumeros ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: (value) {
        if (obligatorio && (value == null || value.isEmpty)) {
          return 'Este campo es obligatorio';
        }
        return null;
      },
    );
  }

  Widget _radioTarea(ProcesoModel proceso, String tipo) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: tipo,
          groupValue: proceso.tipoTarea,
          onChanged: (v) => setState(() => proceso.tipoTarea = v!),
          activeColor: const Color(0xFF4CAF50),
        ),
        Text(tipo),
      ],
    );
  }

  void _mostrarDialogoEliminarTodosProcesos() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar todos los procesos'),
        content: const Text(
            '¿Está seguro de que desea eliminar todos los procesos? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              setState(() => procesos.clear());
              Navigator.pop(context);
              _mostrarSnackBar('Todos los procesos han sido eliminados', Colors.orange);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar todos'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoEliminarTodasFirmas() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar todas las firmas'),
        content: const Text(
            '¿Está seguro de que desea eliminar todas las firmas? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              setState(() => firmas.clear());
              Navigator.pop(context);
              _mostrarSnackBar('Todas las firmas han sido eliminadas', Colors.orange);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar todas'),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // 🎯 DIÁLOGO DE ACCIÓN CORRECTIVA (MANTENIDO DEL ORIGINAL)
  // ==========================================================
  void _abrirAccionDialog(ProcesoModel proceso) {
    final accionCtrl = TextEditingController();
    final responsableCtrl = TextEditingController();
    File? evidencia;
    String prioridad = 'Media';
    DateTime? fechaLimite;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Registrar Acción Correctiva',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _inputValidado(accionCtrl, 'Acción Correctiva / Preventiva *',
                    obligatorio: true, maxLines: 3),
                const SizedBox(height: 12),
                _inputValidado(responsableCtrl, 'Responsable *',
                    obligatorio: true),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Prioridad:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: prioridad,
                      items: const [
                        DropdownMenuItem(value: 'Baja', child: Text('Baja')),
                        DropdownMenuItem(value: 'Media', child: Text('Media')),
                        DropdownMenuItem(value: 'Alta', child: Text('Alta')),
                      ],
                      onChanged: (v) =>
                          setStateDialog(() => prioridad = v ?? 'Media'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(
                    fechaLimite == null
                        ? 'Seleccionar Fecha Límite *'
                        : DateFormat('dd/MM/yyyy').format(fechaLimite!),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setStateDialog(() => fechaLimite = picked);
                    }
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.camera_alt, color: Color(0xFF4CAF50)),
                  label: const Text('Agregar evidencia (opcional)'),
                  onPressed: () async {
                    final XFile? image =
                    await _picker.pickImage(source: ImageSource.camera);
                    if (image != null) {
                      setStateDialog(() => evidencia = File(image.path));
                    }
                  },
                ),
                if (evidencia != null) ...[
                  const SizedBox(height: 8),
                  Image.file(evidencia!, height: 120, fit: BoxFit.cover),
                  TextButton(
                    onPressed: () => setStateDialog(() => evidencia = null),
                    child: const Text('Quitar evidencia'),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                if (accionCtrl.text.isEmpty ||
                    responsableCtrl.text.isEmpty ||
                    fechaLimite == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Complete todos los campos obligatorios'),
                    backgroundColor: Colors.redAccent,
                  ));
                  return;
                }

                setState(() {
                  proceso.accion = {
                    'accion': accionCtrl.text,
                    'responsable': responsableCtrl.text,
                    'fecha_limite': fechaLimite,
                    'prioridad': prioridad,
                    'evidencia': evidencia?.path,
                    'estado': 'Pendiente',
                    'fecha_registro': DateTime.now(),
                  };
                });

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Acción Correctiva registrada correctamente'),
                  backgroundColor: Color(0xFF4CAF50),
                ));
              },
              icon: const Icon(Icons.save, size: 18),
              label: const Text('Guardar Acción'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}