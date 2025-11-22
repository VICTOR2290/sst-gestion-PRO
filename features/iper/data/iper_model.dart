class IPER {
  final String id;
  final String empresa;
  final String actividad;
  final DateTime fecha;
  final List<Map<String, dynamic>> procesos;

  IPER({
    required this.id,
    required this.empresa,
    required this.actividad,
    required this.fecha,
    required this.procesos,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'empresa': empresa,
    'actividad': actividad,
    'fecha': fecha.toIso8601String(),
    'procesos': procesos,
  };

  factory IPER.fromMap(Map<String, dynamic> map) => IPER(
    id: map['id'] ?? '',
    empresa: map['empresa'] ?? '',
    actividad: map['actividad'] ?? '',
    fecha: DateTime.parse(map['fecha']),
    procesos: List<Map<String, dynamic>>.from(map['procesos'] ?? []),
  );
}
