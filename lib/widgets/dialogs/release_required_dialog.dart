import 'package:flutter/material.dart';

import '../neumorphic_container.dart';

class ReleaseRequiredDialog {
  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFEEEEEE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFFF9800),
              size: 28,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Registros Activos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E3239),
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Primero debes liberar todos los registros antes de cerrar el turno.',
          style: TextStyle(fontSize: 16, color: Color(0xFF757575)),
        ),
        actions: [
          NeumorphicButton(
            onPressed: () => Navigator.of(context).pop(),
            backgroundColor: const Color(0xFF4A90E2),
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: const Text(
              'Entendido',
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
}