import 'package:flutter/material.dart';

import '../models/turno.dart';
import '../models/registro.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/registro_card.dart';
import '../widgets/neumorphic_container.dart';
import '../widgets/turno_info_card.dart';
import '../widgets/precio_tiempo_inputs.dart';
import '../widgets/dialogs/error_dialog.dart';
import '../widgets/dialogs/confirm_dialog.dart';
import '../widgets/dialogs/registro_options_dialog.dart';
import '../widgets/dialogs/release_required_dialog.dart';
import '../services/turno_service.dart';
import '../utils/validators.dart';

import 'package:uuid/uuid.dart';

import 'summary_screen.dart';

class OperationScreen extends StatefulWidget {
  final Turno turnoActivo;

  const OperationScreen({super.key, required this.turnoActivo});

  @override
  State<OperationScreen> createState() => _OperationScreenState();
}

class _OperationScreenState extends State<OperationScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();
  late final TurnoService _turnoService = TurnoService(_dbHelper);
  List<Registro> _registrosEnCurso = [];
  bool _isLoading = true;

  // Controladores para precio y tiempo
  final TextEditingController _precioController = TextEditingController();
  final TextEditingController _tiempoController = TextEditingController();

  // Estado para bloquear inputs después del primer registro
  bool _inputsBloqueados = false;

  // Variables para guardar valores configurados
  double _precioConfigurado = 0.0;
  int _tiempoConfigurado = 0;

  // Mapa para guardar datos temporales de registros (no se guardan en BD)
  final Map<String, Map<String, String?>> _datosTemporalesRegistros = {};

  @override
  void initState() {
    super.initState();
    _cargarRegistrosEnCurso();
  }

  @override
  void dispose() {
    _precioController.dispose();
    _tiempoController.dispose();
    super.dispose();
  }

  Future<void> _cargarRegistrosEnCurso() async {
    try {
      final registros = await _dbHelper.getRegistrosEnCurso();

      // Restaurar datos temporales desde el mapa en memoria
      final registrosConDatos = registros.map((registro) {
        final datosTemp = _datosTemporalesRegistros[registro.id];
        if (datosTemp != null) {
          return registro.copyWith(
            genero: datosTemp['genero'],
            prendaSuperior: datosTemp['prendaSuperior'],
            colorSuperior: datosTemp['colorSuperior'],
            prendaInferior: datosTemp['prendaInferior'],
            colorInferior: datosTemp['colorInferior'],
            descripcion: datosTemp['descripcion'],
          );
        }
        return registro;
      }).toList();

      if (mounted) {
        setState(() {
          _registrosEnCurso = registrosConDatos;
          _isLoading = false;
          // Los inputs se bloquean con el primer registro y NO se vuelven
          // a habilitar aunque se liberen todos (solo al iniciar un turno nuevo).
          if (registros.isNotEmpty) {
            _inputsBloqueados = true;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        await ErrorDialog.show(
          context,
          'Error',
          'Error al cargar registros: $e',
        );
      }
    }
  }

  Future<void> _registrarEntrada() async {
    // Validar inputs antes de registrar
    final precio = double.tryParse(_precioController.text.trim()) ?? 0.0;
    final tiempo = int.tryParse(_tiempoController.text.trim()) ?? 0;

    final error = validarPrecioTiempo(precio, tiempo);
    if (error != null) {
      await ErrorDialog.show(context, error.titulo, error.mensaje);
      return;
    }

    // Mostrar diálogo de opciones de registro
    final opciones = await RegistroOptionsDialog.show(context);

    if (opciones == null) {
      // Usuario canceló el diálogo
      return;
    }

    try {
      // Guardar valores configurados
      _precioConfigurado = precio;
      _tiempoConfigurado = tiempo;

      final registroId = _uuid.v4();

      // Guardar datos temporales en memoria
      _datosTemporalesRegistros[registroId] = {
        'genero': opciones['genero'],
        'prendaSuperior': opciones['prendaSuperior'],
        'colorSuperior': opciones['colorSuperior'],
        'prendaInferior': opciones['prendaInferior'],
        'colorInferior': opciones['colorInferior'],
        'descripcion': opciones['descripcion'],
      };

      final nuevoRegistro = Registro(
        id: registroId,
        turnoId: widget.turnoActivo.id,
        fechaHoraEntrada: DateTime.now(),
        estado: ESTADO_REGISTRO_EN_CURSO,
        // Información temporal (no se guarda en BD)
        genero: opciones['genero'],
        prendaSuperior: opciones['prendaSuperior'],
        colorSuperior: opciones['colorSuperior'],
        prendaInferior: opciones['prendaInferior'],
        colorInferior: opciones['colorInferior'],
        descripcion: opciones['descripcion'],
      );

      await _dbHelper.insertRegistro(nuevoRegistro);

      await _cargarRegistrosEnCurso();

      // Bloquear inputs después del primer registro
      if (mounted) {
        setState(() {
          _inputsBloqueados = true;
        });
      }
    } catch (e) {
      if (mounted) {
        await ErrorDialog.show(
          context,
          'Error',
          'Error al registrar entrada: $e',
        );
      }
    }
  }

  Future<void> _finalizarRegistro(Registro registro) async {
    try {
      // Limpiar datos temporales del registro
      _datosTemporalesRegistros.remove(registro.id);

      final registroActualizado = registro.copyWith(
        estado: ESTADO_REGISTRO_TERMINADO,
      );

      await _dbHelper.updateRegistro(registroActualizado);

      await _cargarRegistrosEnCurso();
    } catch (e) {
      if (mounted) {
        await ErrorDialog.show(
          context,
          'Error',
          'Error al finalizar registro: $e',
        );
      }
    }
  }

  Future<void> _cerrarTurno() async {
    // 1ª validación: no se puede cerrar si hay registros en curso
    if (_registrosEnCurso.isNotEmpty) {
      await ReleaseRequiredDialog.show(context);
      return;
    }

    // 2ª validación: confirmación para cerrar el turno
    final confirmar = await ConfirmDialog.show(
      context,
      'Cerrar Turno',
      '¿Estás seguro de que deseas cerrar el turno?',
    );

    if (confirmar != true) return;

    try {
      final turnoActualizado =
          await _turnoService.cerrarTurno(widget.turnoActivo);
      final totalRegistros =
          await _turnoService.contarRegistros(turnoActualizado);
      final totalDinero = totalRegistros * _precioConfigurado;

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => SummaryScreen(
              turno: turnoActualizado,
              totalRegistros: totalRegistros,
              totalDinero: totalDinero,
              precioPorBoleto: _precioConfigurado,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        await ErrorDialog.show(
          context,
          'Error',
          'Error al cerrar turno: $e',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEEEEEE),
        elevation: 0,
        title: const Text(
          'Panel de Operación',
          style: TextStyle(color: Color(0xFF2E3239)),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: NeumorphicButton(
              onPressed: _cerrarTurno,
              borderRadius: 24,
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.close, color: Color(0xFF2E3239)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Información del turno
            SizedBox(
              width: double.infinity,
              child: TurnoInfoCard(
                nombreOperador: widget.turnoActivo.nombreTrabajador,
                fechaInicio: widget.turnoActivo.fechaInicio,
              ),
            ),
            const SizedBox(height: 16),

            // Inputs de precio y tiempo
            PrecioTiempoInputs(
              precioController: _precioController,
              tiempoController: _tiempoController,
              enabled: !_inputsBloqueados,
            ),
            const SizedBox(height: 24),

            // Botón grande para registrar entrada
            Center(
              child: NeumorphicButton(
                onPressed: _registrarEntrada,
                backgroundColor: const Color(0xFF4CAF50),
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 32,
                ),
                child: const Text(
                  'Registrar',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Lista de tarjetas de registros en curso
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _registrosEnCurso.isEmpty
                  ? Center(
                      child: Text(
                        'No hay registros en curso',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _registrosEnCurso.length,
                      itemBuilder: (context, index) {
                        final registro = _registrosEnCurso[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: RegistroCard(
                            registro: registro,
                            onFinalizar: () => _finalizarRegistro(registro),
                            tiempoMinutos: _tiempoConfigurado,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
