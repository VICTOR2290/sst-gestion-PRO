//////////////  INICIO PARTE 1  //////////////

// ===============================================================
// 📝 FORM INTELIGENTE SST – ACCIDENTE / INCIDENTE / AMBIENTAL
// Versión corporativa FL-SST-04 Ed. 01
// Autor: Victor Arroyo – Adaptado para SST Management
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sst_management/core/widgets/base_screen.dart';

class IncidentFormView extends StatefulWidget {
  final String? incidentId; // si viene → estamos editando

  const IncidentFormView({super.key, this.incidentId});

  @override
  State<IncidentFormView> createState() => _IncidentFormViewState();
}

class _IncidentFormViewState extends State<IncidentFormView> {
  //--------------------------------------------------------------
  // CONTROLADORES
  //--------------------------------------------------------------
  final _formKey = GlobalKey<FormState>();

  bool _loading = false;

  // DATOS GENERALES
  final _nombreCtrl = TextEditingController();
  final _edadCtrl = TextEditingController();
  final _ocupacionCtrl = TextEditingController();
  final _tiempoEmpresaCtrl = TextEditingController();
  final _experienciaAniosCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _lugarCtrl = TextEditingController();

  // INCIDENTE / ACCIDENTE / AMBIENTAL
  final _testigo1Ctrl = TextEditingController();
  final _testigo2Ctrl = TextEditingController();
  final _agenteCtrl = TextEditingController();

  // INCIDENTE BÁSICO
  final _accionesInmediatasCtrl = TextEditingController();
  final _descripcionIncidenteCtrl = TextEditingController();

  // AMBIENTAL
  final _sustanciaCtrl = TextEditingController();
  final _cantidadCtrl = TextEditingController();
  final _areaAfectadaCtrl = TextEditingController();

  // INVESTIGACIÓN
  final _personasEntrevistadasCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _causasCtrl = TextEditingController();
  final _arbolCausasCtrl = TextEditingController();

  // MEDIDAS PREVENTIVAS
  List<Map<String, String>> medidas = [
    {"accion": "", "responsable": "", "plazo": ""}
  ];

  // INFORME MÉDICO
  final _descripcionLesionCtrl = TextEditingController();
  final _diagnosticoCtrl = TextEditingController();
  final _centroAtencionCtrl = TextEditingController();
  final _diasReposoCtrl = TextEditingController();

  // OBSERVACIONES
  final _obsCorrectorasCtrl = TextEditingController();
  final _cierreAccionesCtrl = TextEditingController();
  final _leccionesCtrl = TextEditingController();

  //--------------------------------------------------------------
  // ESTADOS DE SELECCIÓN
  //--------------------------------------------------------------
  String _tipo = "Accidente"; // Accidente | Incidente | Ambiental

  DateTime? _fecha;
  TimeOfDay? _hora;

  bool _experienciaSi = false;
  bool _experienciaNo = false;

  bool _enPuestoSi = false;
  bool _enPuestoNo = false;

  bool _trabajoHabitualSi = false;
  bool _trabajoHabitualNo = false;

  bool _reposoSi = false;
  bool _reposoNo = false;

  String _tipoLesion = ""; // Leve | Grave | Muy grave

  // parte del cuerpo lesionada
  String _parteCuerpo = "Cabeza";
  final List<String> _partesCuerpo = [
    "Cabeza",
    "Cara",
    "Ojos",
    "Cuello",
    "Hombro",
    "Brazo",
    "Codo",
    "Muñeca",
    "Mano",
    "Dedos",
    "Tórax",
    "Abdomen",
    "Cadera",
    "Pierna",
    "Rodilla",
    "Tobillo",
    "Pie",
    "Múltiples",
    "Otra"
  ];
  final _parteCuerpoOtraCtrl = TextEditingController();

  //--------------------------------------------------------------
  // CARGAR DATOS SI ESTAMOS EDITANDO
  //--------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    if (widget.incidentId != null) {
      _cargarDatos();
    }
  }

  Future<void> _cargarDatos() async {
    final doc = await FirebaseFirestore.instance
        .collection("incidentes_sst")
        .doc(widget.incidentId)
        .get();

    if (!doc.exists) return;

    final data = doc.data()!;

    setState(() {
      _tipo = data["tipo"] ?? "Accidente";

      // datos generales
      _nombreCtrl.text = data["generales"]["nombre"] ?? "";
      _edadCtrl.text = data["generales"]["edad"] ?? "";
      _ocupacionCtrl.text = data["generales"]["ocupacion"] ?? "";
      _tiempoEmpresaCtrl.text = data["generales"]["tiempoEmpresa"] ?? "";
      _experienciaSi = data["generales"]["experienciaCargo"] == "SI";
      _experienciaNo = data["generales"]["experienciaCargo"] == "NO";
      _experienciaAniosCtrl.text = data["generales"]["experienciaAnios"] ?? "";
      _areaCtrl.text = data["generales"]["areaDepartamento"] ?? "";
      _lugarCtrl.text = data["generales"]["lugar"] ?? "";

      Timestamp ts = data["generales"]["fecha"];
      final dt = ts.toDate();
      _fecha = DateTime(dt.year, dt.month, dt.day);
      _hora = TimeOfDay(hour: dt.hour, minute: dt.minute);

      // ACCIDENTE
      if (data["accidente"] != null) {
        final a = data["accidente"];
        _testigo1Ctrl.text = a["testigo1"] ?? "";
        _testigo2Ctrl.text = a["testigo2"] ?? "";
        _enPuestoSi = a["enPuesto"] == "SI";
        _enPuestoNo = a["enPuesto"] == "NO";
        _trabajoHabitualSi = a["trabajoHabitual"] == "SI";
        _trabajoHabitualNo = a["trabajoHabitual"] == "NO";
        _agenteCtrl.text = a["agenteMaterial"] ?? "";
      }

      // INCIDENTE
      if (data["incidente"] != null) {
        final i = data["incidente"];
        _descripcionIncidenteCtrl.text = i["descripcion"] ?? "";
        _accionesInmediatasCtrl.text = i["acciones"] ?? "";
        _testigo1Ctrl.text = i["testigo1"] ?? "";
        _testigo2Ctrl.text = i["testigo2"] ?? "";
      }

      // AMBIENTAL
      if (data["ambiental"] != null) {
        final amb = data["ambiental"];
        _sustanciaCtrl.text = amb["sustancia"] ?? "";
        _cantidadCtrl.text = amb["cantidad"] ?? "";
        _areaAfectadaCtrl.text = amb["areaAfectada"] ?? "";
        _accionesInmediatasCtrl.text = amb["acciones"] ?? "";
      }

      // investigación
      _personasEntrevistadasCtrl.text =
          data["investigacion"]["entrevistados"] ?? "";
      _descripcionCtrl.text = data["investigacion"]["descripcion"] ?? "";
      _causasCtrl.text = data["investigacion"]["causas"] ?? "";
      _arbolCausasCtrl.text = data["investigacion"]["arbol"] ?? "";

      // medidas
      medidas = List<Map<String, String>>.from(
          data["medidasPreventivas"]?.map((m) => Map<String, String>.from(m)) ??
              []);

      // médico
      if (data["medico"] != null) {
        final m = data["medico"];
        _descripcionLesionCtrl.text = m["descripcion"] ?? "";
        _tipoLesion = m["grado"] ?? "";
        _parteCuerpo = m["parteCuerpo"] ?? "Cabeza";
        _parteCuerpoOtraCtrl.text = m["parteCuerpoOtra"] ?? "";
        _reposoSi = m["reposo"] == "SI";
        _reposoNo = m["reposo"] == "NO";
        _centroAtencionCtrl.text = m["centro"] ?? "";
        _diagnosticoCtrl.text = m["diagnostico"] ?? "";
        _diasReposoCtrl.text = m["diasReposo"] ?? "";
      }

      // observaciones, cierre, lecciones
      _obsCorrectorasCtrl.text = data["obsCorrectoras"] ?? "";
      _cierreAccionesCtrl.text = data["cierreAcciones"] ?? "";
      _leccionesCtrl.text = data["leccionesAprendidas"] ?? "";
    });
  }

//////////////////////////////////////////////////////
//           AQUI TERMINA PARTE 1
//////////////////////////////////////////////////////
//////////////  INICIO PARTE 2  //////////////

  //--------------------------------------------------------------
  // GUARDAR
  //--------------------------------------------------------------
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_fecha == null || _hora == null) {
      _msg("Debe seleccionar fecha y hora", Colors.red);
      return;
    }

    setState(() => _loading = true);

    final dateTime = DateTime(
      _fecha!.year,
      _fecha!.month,
      _fecha!.day,
      _hora!.hour,
      _hora!.minute,
    );

    //----------------------------------------------------------
    //   🔥 LÓGICA INTELIGENTE
    //   Para Incidente / Ambiental NO guarda datos innecesarios
    //----------------------------------------------------------

    final generales = {
      "nombre": _tipo == "Accidente" ? _nombreCtrl.text.trim() : "",
      "edad": _tipo == "Accidente" ? _edadCtrl.text.trim() : "",
      "ocupacion": _tipo == "Accidente" ? _ocupacionCtrl.text.trim() : "",
      "tiempoEmpresa":
      _tipo == "Accidente" ? _tiempoEmpresaCtrl.text.trim() : "",
      "experienciaCargo": _tipo == "Accidente"
          ? (_experienciaSi ? "SI" : "NO")
          : "",
      "experienciaAnios":
      _tipo == "Accidente" ? _experienciaAniosCtrl.text.trim() : "",
      "areaDepartamento": _tipo == "Accidente" ? _areaCtrl.text.trim() : "",
      "fecha": Timestamp.fromDate(dateTime),
      "lugar": _lugarCtrl.text.trim(),
    };

    //----------------------------------------------------------
    // BLOQUES SEGÚN TIPO DE EVENTO
    //----------------------------------------------------------
    Map<String, dynamic>? accidente;
    Map<String, dynamic>? incidente;
    Map<String, dynamic>? ambiental;

    if (_tipo == "Accidente") {
      accidente = {
        "testigo1": _testigo1Ctrl.text.trim(),
        "testigo2": _testigo2Ctrl.text.trim(),
        "enPuesto": _enPuestoSi ? "SI" : "NO",
        "trabajoHabitual": _trabajoHabitualSi ? "SI" : "NO",
        "agenteMaterial": _agenteCtrl.text.trim(),
      };
    }

    if (_tipo == "Incidente") {
      incidente = {
        "descripcion": _descripcionIncidenteCtrl.text.trim(),
        "acciones": _accionesInmediatasCtrl.text.trim(),
        "testigo1": _testigo1Ctrl.text.trim(),
        "testigo2": _testigo2Ctrl.text.trim(),
      };
    }

    if (_tipo == "Ambiental") {
      ambiental = {
        "sustancia": _sustanciaCtrl.text.trim(),
        "cantidad": _cantidadCtrl.text.trim(),
        "areaAfectada": _areaAfectadaCtrl.text.trim(),
        "acciones": _accionesInmediatasCtrl.text.trim(),
      };
    }

    final investigacion = _tipo == "Accidente"
        ? {
      "entrevistados": _personasEntrevistadasCtrl.text.trim(),
      "descripcion": _descripcionCtrl.text.trim(),
      "causas": _causasCtrl.text.trim(),
      "arbol": _arbolCausasCtrl.text.trim(),
    }
        : null;

    final medico = _tipo == "Accidente"
        ? {
      "descripcion": _descripcionLesionCtrl.text.trim(),
      "grado": _tipoLesion,
      "parteCuerpo": _parteCuerpo,
      "parteCuerpoOtra":
      _parteCuerpo == "Otra" ? _parteCuerpoOtraCtrl.text.trim() : "",
      "reposo": _reposoSi ? "SI" : "NO",
      "diasReposo": _diasReposoCtrl.text.trim(),
      "centro": _centroAtencionCtrl.text.trim(),
      "diagnostico": _diagnosticoCtrl.text.trim(),
    }
        : null;

    final data = {
      "tipo": _tipo,
      "generales": generales,
      "accidente": accidente,
      "incidente": incidente,
      "ambiental": ambiental,
      "investigacion": investigacion,
      "medidasPreventivas": medidas,
      "medico": medico,
      "obsCorrectoras": _obsCorrectorasCtrl.text.trim(),
      "cierreAcciones": _cierreAccionesCtrl.text.trim(),
      "leccionesAprendidas": _leccionesCtrl.text.trim(),
      "creadoEn": FieldValue.serverTimestamp(),
      "actualizadoEn": FieldValue.serverTimestamp(),
    };

    try {
      final col = FirebaseFirestore.instance.collection("incidentes_sst");

      if (widget.incidentId == null) {
        await col.add(data);
      } else {
        await col.doc(widget.incidentId).update(data);
      }

      _msg("Registro guardado correctamente", Colors.green);
      if (mounted) context.go("/incidentes");
    } catch (e) {
      _msg("Error al guardar: $e", Colors.red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ------------------------------------------------------------
  void _msg(String t, Color c) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t), backgroundColor: c));
  }

  //--------------------------------------------------------------
  // UI PRINCIPAL
  //--------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return BaseScreen(
        title: widget.incidentId == null
            ? "Nuevo Reporte SST"
            : "Editar Reporte SST",
        child: Form(
            key: _formKey,
            child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                _selectorTipoEvento(),
            const SizedBox(height: 20),

            //------------------------------------------------------
            // 1) DATOS GENERALES (solo accidentes)
            //------------------------------------------------------
            if (_tipo == "Accidente") ...[
        _titulo("DATOS GENERALES"),
    _input("Nombre", _nombreCtrl),
    _input("Edad", _edadCtrl, tipo: TextInputType.number),
    _input("Ocupación", _ocupacionCtrl),
    _input("Área/Depto", _areaCtrl),
    _input("Tiempo en la empresa (años)", _tiempoEmpresaCtrl,
    tipo: TextInputType.number),

    _subtitulo("Experiencia en el cargo"),
    _siNoRow(_experienciaSi, _experienciaNo, (v) {
    setState(() {
    _experienciaSi = v;
    _experienciaNo = !v;
    });
    }),
    if (_experienciaSi)
    _input("Cuántos años de experiencia", _experienciaAniosCtrl,
    tipo: TextInputType.number),
    ],

    const SizedBox(height: 10),
    _fechaHoraPicker(),
    _input("Lugar exacto de ocurrencia", _lugarCtrl),

//////////////////////////////////////////////////////
//           AQUI TERMINA PARTE 2
//////////////////////////////////////////////////////

//////////////  INICIO PARTE 3  //////////////


                  //------------------------------------------------------
                  // 2) DATOS SEGÚN TIPO
                  //------------------------------------------------------
                  const SizedBox(height: 30),
                  _titulo("DATOS DEL EVENTO"),

                  if (_tipo == "Accidente") ..._formAccidente(),
                  if (_tipo == "Incidente") ..._formIncidente(),
                  if (_tipo == "Ambiental") ..._formAmbiental(),

                  //------------------------------------------------------
                  // 3) INVESTIGACIÓN (solo accidentes)
                  //------------------------------------------------------
                  if (_tipo == "Accidente") ...[
                    const SizedBox(height: 30),
                    _titulo("DATOS DE LA INVESTIGACIÓN"),
                    _input("Personas entrevistadas", _personasEntrevistadasCtrl),
                    _textArea("Descripción del accidente/incidente", _descripcionCtrl),
                    _textArea("Causas principales", _causasCtrl),
                    _textArea("Árbol de causas (principales)", _arbolCausasCtrl),
                  ],

                  //------------------------------------------------------
                  // 4) MEDIDAS PREVENTIVAS
                  //------------------------------------------------------
                  const SizedBox(height: 30),
                  _titulo("MEDIDAS PREVENTIVAS PROPUESTAS"),
                  _tablaMedidas(),

                  //------------------------------------------------------
                  // 5) INFORME MÉDICO (solo accidentes)
                  //------------------------------------------------------
                  if (_tipo == "Accidente") ...[
                    const SizedBox(height: 30),
                    _titulo("INFORME DE ASISTENCIA"),
                    _textArea("Descripción de la lesión", _descripcionLesionCtrl),
                    _selectParteCuerpo(),
                    _subtitulo("Grado de lesión"),
                    _selectLesion(),

                    _subtitulo("¿Tiene reposo?"),
                    _siNoRow(_reposoSi, _reposoNo, (v) {
                      setState(() {
                        _reposoSi = v;
                        _reposoNo = !v;
                      });
                    }),

                    if (_reposoSi)
                      _input("Días de reposo", _diasReposoCtrl,
                          tipo: TextInputType.number),

                    _input("Centro al que fue trasladado", _centroAtencionCtrl),
                    _textArea("Diagnóstico médico", _diagnosticoCtrl),
                  ],

                  //------------------------------------------------------
                  // 6) OBSERVACIONES / CIERRE / LECCIONES
                  //------------------------------------------------------
                  const SizedBox(height: 30),
                  _titulo("OBSERVACIONES"),
                  _textArea("Soluciones adoptadas", _obsCorrectorasCtrl),

                  _titulo("CIERRE DE ACCIONES"),
                  _textArea("Describir acciones y eficacia", _cierreAccionesCtrl),

                  const SizedBox(height: 20),
                  _titulo("LECCIONES APRENDIDAS"),
                  _textArea("Compartir aprendizaje clave", _leccionesCtrl),

                  const SizedBox(height: 40),
                  _btnGuardar(),
                  const SizedBox(height: 50),
                ],
            ),
        ),
    );
  }

  //--------------------------------------------------------------
  // SUB-FORMULARIOS INTELIGENTES
  //--------------------------------------------------------------

  List<Widget> _formAccidente() {
    return [
      _input("Testigo 1", _testigo1Ctrl),
      _input("Testigo 2", _testigo2Ctrl),

      _subtitulo("¿Estaba en su puesto?"),
      _siNoRow(_enPuestoSi, _enPuestoNo, (v) {
        setState(() {
          _enPuestoSi = v;
          _enPuestoNo = !v;
        });
      }),

      _subtitulo("¿Era su trabajo habitual?"),
      _siNoRow(_trabajoHabitualSi, _trabajoHabitualNo, (v) {
        setState(() {
          _trabajoHabitualSi = v;
          _trabajoHabitualNo = !v;
        });
      }),

      _input("Agente material que intervino", _agenteCtrl),
    ];
  }

  List<Widget> _formIncidente() {
    return [
      _input("Testigo 1", _testigo1Ctrl),
      _input("Testigo 2", _testigo2Ctrl),
      _textArea("Descripción del incidente", _descripcionIncidenteCtrl),
      _textArea("Acciones inmediatas", _accionesInmediatasCtrl),
    ];
  }

  List<Widget> _formAmbiental() {
    return [
      _input("Sustancia derramada/emitida", _sustanciaCtrl),
      _input("Cantidad aproximada", _cantidadCtrl),
      _input("Área afectada", _areaAfectadaCtrl),
      _textArea("Acciones inmediatas", _accionesInmediatasCtrl),
    ];
  }

  //--------------------------------------------------------------
  // CAMPOS REUTILIZABLES
  //--------------------------------------------------------------

  Widget _selectorTipoEvento() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _titulo("Tipo de Evento"),
        Row(
          children: [
            _btnTipo("Accidente"),
            const SizedBox(width: 10),
            _btnTipo("Incidente"),
            const SizedBox(width: 10),
            _btnTipo("Ambiental"),
          ],
        ),
      ],
    );
  }

  Widget _btnTipo(String t) {
    final selected = _tipo == t;
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? Colors.blue.shade100 : null,
        ),
        onPressed: () => setState(() => _tipo = t),
        child: Text(t),
      ),
    );
  }

  Widget _input(String label, TextEditingController ctrl,
      {TextInputType? tipo}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        keyboardType: tipo,
        validator: (v) =>
        v == null || v.isEmpty ? "Campo obligatorio" : null,
        decoration: InputDecoration(
          labelText: label,
          border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _textArea(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        maxLines: 4,
        decoration: InputDecoration(
          labelText: label,
          border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _selectLesion() {
    return Row(
      children: [
        _lesionBtn("Leve"),
        const SizedBox(width: 10),
        _lesionBtn("Grave"),
        const SizedBox(width: 10),
        _lesionBtn("Muy grave"),
      ],
    );
  }

  Widget _lesionBtn(String tipo) {
    final selected = _tipoLesion == tipo;
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? Colors.blue.shade100 : null,
        ),
        onPressed: () => setState(() => _tipoLesion = tipo),
        child: Text(tipo),
      ),
    );
  }

  Widget _selectParteCuerpo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _subtitulo("Parte del cuerpo lesionada"),
        DropdownButtonFormField<String>(
          value: _parteCuerpo,
          items: _partesCuerpo
              .map((p) => DropdownMenuItem(value: p, child: Text(p)))
              .toList(),
          onChanged: (v) => setState(() => _parteCuerpo = v!),
          decoration: InputDecoration(
            border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        if (_parteCuerpo == "Otra")
          _input("Describa otra parte del cuerpo", _parteCuerpoOtraCtrl),
      ],
    );
  }

  Widget _siNoRow(bool si, bool no, Function(bool) onChanged) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(true),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue),
                color: si ? Colors.blue.withOpacity(0.2) : null,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Text("SI"),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(false),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.red),
                color: no ? Colors.red.withOpacity(0.2) : null,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Text("NO"),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fechaHoraPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _subtitulo("Fecha y hora del suceso"),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final d = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDate: DateTime.now());
                  if (d != null) setState(() => _fecha = d);
                },
                child: Text(_fecha == null
                    ? "Seleccionar fecha"
                    : DateFormat("dd/MM/yyyy").format(_fecha!)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final h = await showTimePicker(
                      context: context, initialTime: TimeOfDay.now());
                  if (h != null) setState(() => _hora = h);
                },
                child: Text(_hora == null
                    ? "Hora"
                    : "${_hora!.hour}:${_hora!.minute.toString().padLeft(2, '0')}"),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tablaMedidas() {
    return Column(
      children: [
        for (int i = 0; i < medidas.length; i++)
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _tablaInput("Acción", i, "accion"),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _tablaInput("Responsable", i, "responsable"),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 100,
                    child: _tablaInput("Plazo", i, "plazo"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                medidas.add({"accion": "", "responsable": "", "plazo": ""});
              });
            },
            icon: const Icon(Icons.add),
            label: const Text("Agregar fila"),
          ),
        ),
      ],
    );
  }

  Widget _tablaInput(String label, int index, String key) {
    return TextFormField(
      initialValue: medidas[index][key],
      onChanged: (v) => medidas[index][key] = v,
      decoration: InputDecoration(
        labelText: label,
        border:
        OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _titulo(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 10),
      child: Text(
        t,
        style:
        GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _subtitulo(String t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 8),
      child: Text(
        t,
        style:
        GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _btnGuardar() {
    return ElevatedButton(
      onPressed: _loading ? null : _guardar,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: _loading
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text("Guardar Reporte"),
    );
  }
}

//////////////  FIN PARTE 3 (ARCHIVO COMPLETO)  //////////////
