import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/turno.dart';
import '../utils/constants.dart';
import '../widgets/neumorphic_container.dart';
import '../widgets/dialogs/error_dialog.dart';
import '../widgets/dialogs/warning_dialog.dart';

import 'package:uuid/uuid.dart';

import 'operation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nombreController = TextEditingController();
  bool _isLoading = false;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final Uuid _uuid = const Uuid();

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _iniciarTurno() async {
    if (_nombreController.text.trim().isEmpty) {
      await ErrorDialog.show(
        context,
        'Nombre Requerido',
        'Por favor ingresa tu nombre para iniciar el turno.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Verificar si ya existe un turno activo
      final turnoActivo = await _dbHelper.getTurnoActivo();

      if (turnoActivo != null) {
        // Si ya hay un turno activo, navegar directamente al panel de operación
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => OperationScreen(turnoActivo: turnoActivo),
            ),
          );
        }
        return;
      }

      // Crear nuevo turno
      final nuevoTurno = Turno(
        id: _uuid.v4(),
        nombreTrabajador: _nombreController.text.trim(),
        fechaInicio: DateTime.now(),
        estado: ESTADO_TURNO_ACTIVO,
      );

      await _dbHelper.insertTurno(nuevoTurno);

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => OperationScreen(turnoActivo: nuevoTurno),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        await ErrorDialog.show(
          context,
          'Error',
          'Error al iniciar turno: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _signInWithGoogle() async {
    // TODO: Implementar autenticación con Google en el futuro
    await WarningDialog.show(
      context,
      'Próximamente',
      'Autenticación con Google estará disponible próximamente.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo o título
                  const NeumorphicIcon(icon: Icons.timer, size: 80),
                  const SizedBox(height: 24),
                  const Text(
                    'Polin',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E3239),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Control de Tiempos',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),

                  // Campo de nombre
                  NeumorphicContainer(
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: TextField(
                      controller: _nombreController,
                      decoration: InputDecoration(
                        labelText: 'Nombre del trabajador',
                        hintText: 'Ingresa tu nombre',
                        prefixIcon: const Icon(Icons.person),
                        border: InputBorder.none,
                        labelStyle: const TextStyle(color: Color(0xFF757575)),
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botón Iniciar Turno
                  NeumorphicButton(
                    onPressed: _isLoading ? null : _iniciarTurno,
                    backgroundColor: const Color(0xFF4A90E2),
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Iniciar Turno',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),

                  // Separador
                  Row(
                    children: [
                      Expanded(
                        child: Container(height: 1, color: Colors.grey[300]),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'O',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                      Expanded(
                        child: Container(height: 1, color: Colors.grey[300]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Botón Google
                  NeumorphicButton(
                    onPressed: _signInWithGoogle,
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.g_mobiledata,
                          size: 24,
                          color: Colors.grey[700],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Continuar con Google',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
