import 'package:flutter/material.dart';

import 'dart:async';

import '../models/registro.dart';
import '../utils/constants.dart';
import 'neumorphic_container.dart';
import 'dialogs/confirm_dialog.dart';

class RegistroCard extends StatefulWidget {
  final Registro registro;
  final VoidCallback onFinalizar;
  final int tiempoMinutos;

  const RegistroCard({
    super.key,
    required this.registro,
    required this.onFinalizar,
    this.tiempoMinutos = 15,
  });

  @override
  State<RegistroCard> createState() => _RegistroCardState();
}

class _RegistroCardState extends State<RegistroCard>
    with SingleTickerProviderStateMixin {
  late Duration _tiempoRestante;
  late Duration _tiempoExcedido;
  late Timer _timer;
  bool _isAlert = false;
  late final AnimationController _glowController;

  int get _tiempoTotalMinutos =>
      widget.tiempoMinutos > 0 ? widget.tiempoMinutos : TIEMPO_POR_TURNO;

  /// Hora en la que termina el tiempo del registro.
  DateTime get _horaFin => widget.registro.fechaHoraEntrada.add(
        Duration(minutes: _tiempoTotalMinutos),
      );

  /// Calcula el tiempo restante según la hora real de entrada, para que el
  /// temporizador siga siendo correcto aunque se cierre y reabra la app.
  Duration _calcularRestante() {
    final restante = _horaFin.difference(DateTime.now());
    return restante.isNegative ? Duration.zero : restante;
  }

  /// Tiempo transcurrido desde que terminó el tiempo (tiempo extra).
  Duration _calcularExcedido() {
    final excedido = DateTime.now().difference(_horaFin);
    return excedido.isNegative ? Duration.zero : excedido;
  }

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _tiempoRestante = _calcularRestante();
    _tiempoExcedido = _calcularExcedido();
    _isAlert = _tiempoRestante == Duration.zero;
    if (_isAlert) {
      _glowController.repeat(reverse: true);
    }
    _iniciarTemporizador();
  }

  void _iniciarTemporizador() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      final restante = _calcularRestante();
      final excedido = _calcularExcedido();
      final alerta = restante == Duration.zero;
      final empezoAlerta = alerta && !_isAlert;

      setState(() {
        _tiempoRestante = restante;
        _tiempoExcedido = excedido;
        _isAlert = alerta;
      });

      // Iniciar el parpadeo suave del borde cuando llegue a 00:00
      if (empezoAlerta) {
        _glowController.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _glowController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final card = GestureDetector(
      onTap: () => _mostrarDetalles(context),
      child: NeumorphicContainer(
        depth: _isAlert ? 12 : 8,
        borderRadius: 16,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ID del registro
            Text(
              'Registro #${widget.registro.id.substring(0, 8)}',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
            const SizedBox(height: 5),

            // Información del niño en una sola línea
            if (widget.registro.genero != null ||
                (widget.registro.prendaSuperior != null &&
                    widget.registro.colorSuperior != null) ||
                (widget.registro.prendaInferior != null &&
                    widget.registro.colorInferior != null))
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (widget.registro.genero != null)
                    _buildInfoChip(widget.registro.genero!),
                  if (widget.registro.prendaSuperior != null &&
                      widget.registro.colorSuperior != null)
                    _buildInfoChip(
                      '${widget.registro.prendaSuperior} ${widget.registro.colorSuperior}',
                    ),
                  if (widget.registro.prendaInferior != null &&
                      widget.registro.colorInferior != null)
                    _buildInfoChip(
                      '${widget.registro.prendaInferior} ${widget.registro.colorInferior}',
                    ),
                  // Etiqueta de descripción
                  if (widget.registro.descripcion != null &&
                      widget.registro.descripcion!.isNotEmpty)
                    _buildInfoChip('Con descripción'),
                  if (widget.registro.descripcion == null ||
                      widget.registro.descripcion!.isEmpty)
                    _buildInfoChip('Sin descripción'),
                ],
              ),

            const SizedBox(height: 5),

            // Temporizador
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatDuration(_tiempoRestante),
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: _isAlert
                          ? const Color(0xFFFF5252)
                          : const Color(0xFF2E3239),
                    ),
                  ),
                  if (_isAlert) ...[
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '+${_formatDuration(_tiempoExcedido)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFFF5252),
                            ),
                          ),
                          const Text(
                            'extra',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // Borde rojo con brillo suave y parpadeante cuando el tiempo llegó a 0
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        final t = _isAlert ? _glowController.value : 0.0;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: _isAlert
                ? [
                    BoxShadow(
                      color: const Color(0xFFFF5252)
                          .withValues(alpha: 0.18 + 0.28 * t),
                      blurRadius: 10 + 10 * t,
                      spreadRadius: 1 + 2 * t,
                    ),
                  ]
                : null,
          ),
          foregroundDecoration: _isAlert
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFFF5252)
                        .withValues(alpha: 0.45 + 0.55 * t),
                    width: 2.0 + 1.0 * t,
                  ),
                )
              : null,
          child: child,
        );
      },
      child: card,
    );
  }

  void _mostrarDetalles(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFEEEEEE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFF4A90E2), size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Detalles del Registro',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E3239),
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ID del registro
                Text(
                  'ID: ${widget.registro.id.substring(0, 8)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),

                // Información del niño en etiquetas (una línea)
                if (widget.registro.genero != null ||
                    (widget.registro.prendaSuperior != null &&
                        widget.registro.colorSuperior != null) ||
                    (widget.registro.prendaInferior != null &&
                        widget.registro.colorInferior != null))
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (widget.registro.genero != null)
                        _buildInfoChip(widget.registro.genero!),
                      if (widget.registro.prendaSuperior != null &&
                          widget.registro.colorSuperior != null)
                        _buildInfoChip(
                          '${widget.registro.prendaSuperior} ${widget.registro.colorSuperior}',
                        ),
                      if (widget.registro.prendaInferior != null &&
                          widget.registro.colorInferior != null)
                        _buildInfoChip(
                          '${widget.registro.prendaInferior} ${widget.registro.colorInferior}',
                        ),
                    ],
                  ),

                // Descripción (segunda línea)
                if (widget.registro.descripcion != null &&
                    widget.registro.descripcion!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E0E0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.registro.descripcion!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2E3239),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Temporizador
                const Text(
                  'Tiempo Restante:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: AnimatedBuilder(
                    animation: _glowController,
                    builder: (context, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatDuration(_tiempoRestante),
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: _isAlert
                                ? const Color(0xFFFF5252)
                                : const Color(0xFF2E3239),
                          ),
                        ),
                        if (_isAlert) ...[
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '+${_formatDuration(_tiempoExcedido)}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFFF5252),
                                  ),
                                ),
                                const Text(
                                  'tiempo extra',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF757575),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          NeumorphicButton(
            onPressed: () => Navigator.of(context).pop(),
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: const Text('Cerrar'),
          ),
          NeumorphicButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final confirmar = await ConfirmDialog.show(
                context,
                'Liberar Registro',
                '¿Estás seguro de que deseas liberar este registro?',
              );
              if (confirmar == true) {
                widget.onFinalizar();
              }
            },
            backgroundColor: _isAlert
                ? const Color(0xFFFF5252)
                : const Color(0xFFFF9800),
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: const Text(
              'Liberar',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2E3239),
        ),
      ),
    );
  }
}
