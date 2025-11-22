// ===============================================================
// 🧾 CONTRATISTA MODEL – SST Management
// ===============================================================
class Contratista {
  final String id;
  final String nombre;
  final String empresa;
  final String ruc;
  final String telefono;
  final String correo;
  final double cumplimiento;
  final bool activo;

  Contratista({
    required this.id,
    required this.nombre,
    required this.empresa,
    required this.ruc,
    required this.telefono,
    required this.correo,
    required this.cumplimiento,
    required this.activo,
  });

  factory Contratista.fromMap(String id, Map<String, dynamic> data) {
    return Contratista(
      id: id,
      nombre: data['nombre'] ?? '',
      empresa: data['empresa'] ?? '',
      ruc: data['ruc'] ?? '',
      telefono: data['telefono'] ?? '',
      correo: data['correo'] ?? '',
      cumplimiento: (data['cumplimiento'] ?? 0).toDouble(),
      activo: data['activo'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'empresa': empresa,
      'ruc': ruc,
      'telefono': telefono,
      'correo': correo,
      'cumplimiento': cumplimiento,
      'activo': activo,
    };
  }
}
