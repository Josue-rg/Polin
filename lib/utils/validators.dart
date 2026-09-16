class ErrorValidacion {
  final String titulo;
  final String mensaje;

  const ErrorValidacion(this.titulo, this.mensaje);
}

/// Valida que el precio y el tiempo de un registro sean mayores a 0.
/// Retorna `null` si ambos son válidos, o un [ErrorValidacion] con el
/// título y mensaje para el diálogo de error si algo falta.
ErrorValidacion? validarPrecioTiempo(double precio, int tiempo) {
  if (precio <= 0 && tiempo <= 0) {
    return const ErrorValidacion(
      'Campos Requeridos',
      'No puedes registrar nada si aún no has puesto el precio y el tiempo.',
    );
  }
  if (precio <= 0) {
    return const ErrorValidacion(
      'Precio Requerido',
      'No puedes registrar nada si aún no has puesto el precio.',
    );
  }
  if (tiempo <= 0) {
    return const ErrorValidacion(
      'Tiempo Requerido',
      'No puedes registrar nada si aún no has puesto el tiempo.',
    );
  }
  return null;
}