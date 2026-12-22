class Turno {
  final String id;
  final String nombreTrabajador;
  final DateTime fechaInicio;
  DateTime? fechaFin;
  final String estado; // 'activo' | 'finalizado'
  final double precio; // Precio configurado al primer registro (0 = aún sin configurar)
  final int tiempo; // Minutos configurados al primer registro (0 = aún sin configurar)

  Turno({
    required this.id,
    required this.nombreTrabajador,
    required this.fechaInicio,
    this.fechaFin,
    required this.estado,
    this.precio = 0.0,
    this.tiempo = 0,
  });

  // Convertir a Map para SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre_trabajador': nombreTrabajador,
      'fecha_inicio': fechaInicio.toIso8601String(),
      'fecha_fin': fechaFin?.toIso8601String(),
      'estado': estado,
      'precio': precio,
      'tiempo': tiempo,
    };
  }

  // Crear Turno desde Map de SQLite
  factory Turno.fromMap(Map<String, dynamic> map) {
    return Turno(
      id: map['id'],
      nombreTrabajador: map['nombre_trabajador'],
      fechaInicio: DateTime.parse(map['fecha_inicio']),
      fechaFin:
          map['fecha_fin'] != null ? DateTime.parse(map['fecha_fin']) : null,
      estado: map['estado'],
      precio: (map['precio'] as num?)?.toDouble() ?? 0.0,
      tiempo: (map['tiempo'] as num?)?.toInt() ?? 0,
    );
  }

  // Copia con modificaciones
  Turno copyWith({
    String? id,
    String? nombreTrabajador,
    DateTime? fechaInicio,
    DateTime? fechaFin,
    String? estado,
    double? precio,
    int? tiempo,
  }) {
    return Turno(
      id: id ?? this.id,
      nombreTrabajador: nombreTrabajador ?? this.nombreTrabajador,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
      estado: estado ?? this.estado,
      precio: precio ?? this.precio,
      tiempo: tiempo ?? this.tiempo,
    );
  }
}
