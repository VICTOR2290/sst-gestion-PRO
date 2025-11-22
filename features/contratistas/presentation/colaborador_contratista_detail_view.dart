// ===============================================================
// ℹ️ VISTA – Detalles del Colaborador (CORREGIDO)
// Autor: Victor Arroyo
// Descripción: Muestra únicamente los datos cargados desde el
//              formulario del colaborador.
// ===============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sst_management/core/widgets/base_screen.dart';

class ColaboradorContratistaDetailView extends StatelessWidget {
  final String contratistaId;
  final String colaboradorId;

  const ColaboradorContratistaDetailView({
    super.key,
    required this.contratistaId,
    required this.colaboradorId,
  });

  // --- Función para formatear la fecha ---
  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'No especificada';
    // Asegúrate de tener inicializado 'es_ES' en tu main.dart
    // await initializeDateFormatting('es_ES', null);
    return DateFormat.yMMMMd('es_ES').format(timestamp.toDate());
  }

  // --- Función para convertir booleano a texto ---
  String _boolToText(bool? value) {
    return value == true ? 'Sí' : 'No';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: BaseScreen(
        title: "Detalle del Colaborador",
        child: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('contratistas')
              .doc(contratistaId)
              .collection('colaboradores')
              .doc(colaboradorId)
              .get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error al cargar datos: ${snapshot.error}"));
            }
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("No se encontró el colaborador."));
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;
            final fotoUrl = data['fotoUrl'] as String?;

            // Extraer datos complejos de forma segura
            final epp = data['epp'] as Map<String, dynamic>? ?? {};
            final salud = data['saludOcupacional'] as Map<String, dynamic>? ?? {};
            final enfermedades = salud['enfermedades'] as Map<String, dynamic>? ?? {};

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- SECCIÓN DE IDENTIFICACIÓN ---
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: theme.colorScheme.surfaceVariant,
                        backgroundImage: (fotoUrl != null && fotoUrl.isNotEmpty) ? NetworkImage(fotoUrl) : null,
                        child: (fotoUrl == null || fotoUrl.isEmpty)
                            ? Icon(Icons.person_outline, size: 45, color: theme.colorScheme.onSurfaceVariant)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data['nombreCompleto'] ?? 'Sin Nombre',
                              style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              data['cargo'] ?? 'Cargo no especificado',
                              style: GoogleFonts.poppins(fontSize: 16, color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // --- SECCIÓN DE INFORMACIÓN BÁSICA ---
                  _buildSectionCard(
                    context,
                    title: 'Información Básica',
                    icon: Icons.person_pin_rounded,
                    children: [
                      _buildDetailRow(icon: Icons.fingerprint, label: "Cédula de Identidad", value: data['ci'] ?? 'No especificado'),
                      _buildDetailRow(icon: Icons.water_drop_outlined, label: "Tipo de Sangre", value: data['tipoSangre'] ?? 'No especificado'),
                      _buildDetailRow(icon: Icons.shield_outlined, label: "Nivel de Riesgo", value: data['nivelRiesgo'] ?? 'No especificado'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // --- SECCIÓN DE GESTIÓN SST ---
                  _buildSectionCard(
                    context,
                    title: 'Gestión SST',
                    icon: Icons.health_and_safety_outlined,
                    children: [
                      _buildDetailRow(icon: Icons.calendar_today_outlined, label: "Fecha de Ingreso", value: _formatTimestamp(data['fechaIngreso'] as Timestamp?)),
                      _buildDetailRow(icon: Icons.local_hospital_outlined, label: "¿Tiene IPS?", value: _boolToText(data['tieneIPS'] as bool?)),
                      _buildDetailRow(icon: Icons.school_outlined, label: "¿Recibió Inducción?", value: _boolToText(data['recibioInduccion'] as bool?)),
                      _buildDetailRow(icon: Icons.policy_outlined, label: "¿Recibió Políticas?", value: _boolToText(salud['recibioPoliticas'] as bool?)),
                      _buildDetailRow(icon: Icons.warning_amber_rounded, label: "¿Recibió Riesgos?", value: _boolToText(salud['recibioRiesgos'] as bool?)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // --- SECCIÓN DE EPP ---
                  _buildSectionCard(
                    context,
                    title: 'Equipos de Protección Personal',
                    icon: Icons.construction_outlined,
                    children: [
                      ...epp.entries.where((entry) => entry.value == true).map(
                            (entry) => _buildDetailRow(icon: Icons.check_circle_outline, label: entry.key, value: "Entregado", iconColor: Colors.green),
                      ),
                      if (data['otrosEpp'] != null && data['otrosEpp'].isNotEmpty)
                        _buildDetailRow(icon: Icons.add_box_outlined, label: "Otros EPP", value: data['otrosEpp']),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // --- SECCIÓN DE SALUD OCUPACIONAL ---
                  _buildSectionCard(
                    context,
                    title: 'Salud Ocupacional',
                    icon: Icons.medical_information_outlined,
                    children: [
                      _buildSaludRow("¿En tratamiento médico?", salud['tratamiento'], salud['tratamientoDescripcion']),
                      _buildSaludRow("¿Toma medicamentos?", salud['medicamentos'], salud['medicamentosDescripcion']),

                      // Muestra las enfermedades seleccionadas
                      if (enfermedades.entries.where((e) => e.value == true).isNotEmpty)
                        ...[
                          const Divider(height: 24),
                          Text("Enfermedades declaradas:", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                          const SizedBox(height: 8),
                          ...enfermedades.entries.where((entry) => entry.value == true).map(
                                (entry) => _buildDetailRow(icon: Icons.coronavirus_outlined, label: entry.key, value: "Declarado", iconColor: Colors.red.shade400),
                          ),
                          const Divider(height: 24),
                        ],

                      _buildSaludRow("¿Problemas con EPP?", salud['problemaEpp'], salud['problemaEppDescripcion']),
                      _buildSaludRow("¿Malestar en altura?", salud['malestar'], salud['malestarDescripcion']),
                      _buildSaludRow("¿Sufre de mareos?", salud['mareos'], salud['mareosDescripcion']),
                      _buildSaludRow("¿Limitación física?", salud['limitacion'], salud['limitacionDescripcion']),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/contratistas/$contratistaId/colaboradores/editar/$colaboradorId');
        },
        label: const Text('Editar'),
        icon: const Icon(Icons.edit_outlined),
      ),
    );
  }

  // --- Widgets de construcción de UI ---

  Widget _buildSectionCard(BuildContext context, {required String title, required IconData icon, required List<Widget> children}) {
    final visibleChildren = children.where((child) => child is! SizedBox || (child.height != null && child.height! > 0)).toList();
    if (visibleChildren.isEmpty) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(title, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({required IconData icon, required String label, required String value, Color? iconColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor ?? Colors.blueGrey.shade400, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 15, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ▼▼▼ WIDGET CORREGIDO ▼▼▼
  Widget _buildSaludRow(String pregunta, dynamic respuesta, dynamic descripcion) {
    // Lógica robusta: funciona si 'respuesta' es bool (true) o String ('Sí').
    final bool esSi = (respuesta is bool && respuesta == true) || (respuesta is String && respuesta == 'Sí');

    // Lógica segura para la descripción.
    final String desc = (descripcion is String && descripcion.isNotEmpty) ? descripcion : 'No especificado';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                esSi ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                color: esSi ? Colors.orange.shade700 : Colors.green.shade600,
                size: 18,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(pregunta, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14))),
              Text(
                esSi ? 'Sí' : 'No', // Muestra siempre 'Sí' o 'No'
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: esSi ? Colors.orange.shade800 : Colors.green.shade800),
              ),
            ],
          ),
          // Solo muestra la descripción si la respuesta fue afirmativa.
          if (esSi && desc != 'No especificado')
            Padding(
              padding: const EdgeInsets.only(left: 30, top: 4),
              child: Text(
                desc,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54, fontStyle: FontStyle.italic),
              ),
            ),
        ],
      ),
    );
  }
}