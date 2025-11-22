import 'package:cloud_firestore/cloud_firestore.dart';

// =================================================================
// 📦 MODELO – Colaborador (Nombre de clase corregido y estandarizado)
// =================================================================

// ▼▼▼ ¡CORRECCIÓN CLAVE! La clase ahora se llama 'Colaborador'. ▼▼▼
class Colaborador {
  final String id;
  final String nombreCompleto;
  final String ci;
  final String cargo;
  final DateTime? fechaIngreso;
  final String? tipoSangre;
  final String? nivelRiesgo;
  final bool tieneIPS;
  final bool recibioInduccion;
  final String? fotoUrl;
  final String? fotoPathLocal;
  final String fotoEstado;
  final Map<String, bool> epp;
  final String? otrosEpp;
  final Map<String, dynamic> saludOcupacional;

  Colaborador({
    required this.id,
    required this.nombreCompleto,
    required this.ci,
    required this.cargo,
    this.fechaIngreso,
    this.tipoSangre,
    this.nivelRiesgo,
    required this.tieneIPS,
    required this.recibioInduccion,
    this.fotoUrl,
    this.fotoPathLocal,
    required this.fotoEstado,
    required this.epp,
    this.otrosEpp,
    required this.saludOcupacional,
  });

  factory Colaborador.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Colaborador(
      id: doc.id,
      nombreCompleto: data['nombreCompleto'] ?? '',
      ci: data['ci'] ?? '',
      cargo: data['cargo'] ?? '',
      fechaIngreso: (data['fechaIngreso'] as Timestamp?)?.toDate(),
      tipoSangre: data['tipoSangre'],
      nivelRiesgo: data['nivelRiesgo'],
      tieneIPS: data['tieneIPS'] ?? false,
      recibioInduccion: data['recibioInduccion'] ?? false,
      fotoUrl: data['fotoUrl'],
      fotoPathLocal: data['fotoPathLocal'],
      fotoEstado: data['fotoEstado'] ?? 'no_aplica',
      epp: Map<String, bool>.from(data['epp'] ?? {}),
      otrosEpp: data['otrosEpp'],
      saludOcupacional: Map<String, dynamic>.from(data['saludOcupacional'] ?? {}),
    );
  }
}