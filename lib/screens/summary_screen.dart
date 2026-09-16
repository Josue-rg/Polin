import 'package:flutter/material.dart';

import '../models/turno.dart';
import '../widgets/neumorphic_container.dart';
import '../utils/date_formatters.dart';
import 'login_screen.dart';

class SummaryScreen extends StatelessWidget {
  final Turno turno;
  final int totalRegistros;
  final double totalDinero;
  final double precioPorBoleto;

  const SummaryScreen({
    super.key,
    required this.turno,
    required this.totalRegistros,
    required this.totalDinero,
    required this.precioPorBoleto,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEEEEEE),
        elevation: 0,
        title: const Text(
          'Resumen de Corte',
          style: TextStyle(color: Color(0xFF2E3239)),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Título
            const Text(
              'Corte de Caja',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4A90E2),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Tarjeta con información del turno
            NeumorphicContainer(
              borderRadius: 16,
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Información del Turno',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E3239),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow('Trabajador:', turno.nombreTrabajador),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Hora Inicio:',
                    formatDateTime(turno.fechaInicio),
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Hora Cierre:',
                    turno.fechaFin != null
                        ? formatDateTime(turno.fechaFin!)
                        : 'N/A',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tarjeta con totales
            NeumorphicContainer(
              borderRadius: 16,
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Totales del Turno',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E3239),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    'Total Registros:',
                    '$totalRegistros',
                    isValue: true,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Precio por Boleto:',
                    '\$${precioPorBoleto.toStringAsFixed(2)}',
                    isValue: true,
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    'Total a Entregar:',
                    '\$${totalDinero.toStringAsFixed(2)}',
                    isValue: true,
                    isTotal: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Botón para nuevo turno
            NeumorphicButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
              backgroundColor: const Color(0xFF4A90E2),
              borderRadius: 12,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: const Text(
                'Iniciar Nuevo Turno',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isValue = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 24 : 18,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isTotal ? const Color(0xFF4CAF50) : const Color(0xFF2E3239),
          ),
        ),
      ],
    );
  }
}
