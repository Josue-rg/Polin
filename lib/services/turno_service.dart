import '../models/turno.dart';
import '../utils/constants.dart';
import '../database/database_helper.dart';

/// Encapsula la lógica de cierre de turno para mantener las pantallas ligeras.
class TurnoService {
  final DatabaseHelper _dbHelper;

  TurnoService(this._dbHelper);

  /// Finaliza todos los registros en curso del turno y lo marca como finalizado.
  /// Retorna el turno actualizado con la fecha de cierre.
  Future<Turno> cerrarTurno(Turno turno) async {
    final registros = await _dbHelper.getRegistrosPorTurno(turno.id);

    // Finalizar cualquier registro que siga en curso
    for (final registro in registros) {
      if (registro.estado == ESTADO_REGISTRO_EN_CURSO) {
        await _dbHelper.updateRegistro(
          registro.copyWith(estado: ESTADO_REGISTRO_TERMINADO),
        );
      }
    }

    // Marcar el turno como finalizado con fecha de cierre
    final turnoActualizado = turno.copyWith(
      fechaFin: DateTime.now(),
      estado: ESTADO_TURNO_FINALIZADO,
    );
    await _dbHelper.updateTurno(turnoActualizado);

    return turnoActualizado;
  }

  /// Cuenta todos los registros del turno (para el corte de caja).
  Future<int> contarRegistros(Turno turno) async {
    final registros = await _dbHelper.getRegistrosPorTurno(turno.id);
    return registros.length;
  }
}