class Registro {
  final String id;
  final String turnoId;
  final DateTime fechaHoraEntrada;
  final String estado; // 'en_curso' | 'terminado'

  // Información del niño (AHORA persistida en BD)
  final String? genero;
  final String? prendaSuperior;
  final String? colorSuperior;
  final String? prendaInferior;
  final String? colorInferior;
  final String? descripcion;

  Registro({
    required this.id,
    required this.turnoId,
    required this.fechaHoraEntrada,
    required this.estado,
    this.genero,
    this.prendaSuperior,
    this.colorSuperior,
    this.prendaInferior,
    this.colorInferior,
    this.descripcion,
  });

  // Convertir a Map para SQLite (incluye todos los campos)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'turno_id': turnoId,
      'fecha_hora_entrada': fechaHoraEntrada.toIso8601String(),
      'estado': estado,
      'genero': genero,
      'prenda_superior': prendaSuperior,
      'color_superior': colorSuperior,
      'prenda_inferior': prendaInferior,
      'color_inferior': colorInferior,
      'descripcion': descripcion,
    };
  }

  // Crear Registro desde Map de SQLite
  factory Registro.fromMap(Map<String, dynamic> map) {
    return Registro(
      id: map['id'],
      turnoId: map['turno_id'],
      fechaHoraEntrada: DateTime.parse(map['fecha_hora_entrada']),
      estado: map['estado'],
      genero: map['genero'],
      prendaSuperior: map['prenda_superior'],
      colorSuperior: map['color_superior'],
      prendaInferior: map['prenda_inferior'],
      colorInferior: map['color_inferior'],
      descripcion: map['descripcion'],
    );
  }

  // Copia con modificaciones
  Registro copyWith({
    String? id,
    String? turnoId,
    DateTime? fechaHoraEntrada,
    String? estado,
    String? genero,
    String? prendaSuperior,
    String? colorSuperior,
    String? prendaInferior,
    String? colorInferior,
    String? descripcion,
  }) {
    return Registro(
      id: id ?? this.id,
      turnoId: turnoId ?? this.turnoId,
      fechaHoraEntrada: fechaHoraEntrada ?? this.fechaHoraEntrada,
      estado: estado ?? this.estado,
      genero: genero ?? this.genero,
      prendaSuperior: prendaSuperior ?? this.prendaSuperior,
      colorSuperior: colorSuperior ?? this.colorSuperior,
      prendaInferior: prendaInferior ?? this.prendaInferior,
      colorInferior: colorInferior ?? this.colorInferior,
      descripcion: descripcion ?? this.descripcion,
    );
  }
}
