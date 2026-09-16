import 'package:flutter/material.dart';

import '../utils/date_formatters.dart';
import 'neumorphic_container.dart';

class TurnoInfoCard extends StatelessWidget {
  final String nombreOperador;
  final DateTime fechaInicio;

  const TurnoInfoCard({
    super.key,
    required this.nombreOperador,
    required this.fechaInicio,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicContainer(
      borderRadius: 16,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Operador: $nombreOperador',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E3239),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Inicio: ${formatDateTime(fechaInicio)}',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}