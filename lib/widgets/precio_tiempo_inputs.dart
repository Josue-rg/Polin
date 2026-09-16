import 'package:flutter/material.dart';

import 'neumorphic_container.dart';

class PrecioTiempoInputs extends StatelessWidget {
  final TextEditingController precioController;
  final TextEditingController tiempoController;
  final bool enabled;

  const PrecioTiempoInputs({
    super.key,
    required this.precioController,
    required this.tiempoController,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: NeumorphicContainer(
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            child: TextField(
              controller: precioController,
              enabled: enabled,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Precio',
                hintText: '00.0',
                prefixIcon: Icon(
                  Icons.attach_money,
                  size: 20,
                ),
                border: InputBorder.none,
                labelStyle: const TextStyle(
                  color: Color(0xFF757575),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NeumorphicContainer(
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            child: TextField(
              controller: tiempoController,
              enabled: enabled,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Tiempo',
                hintText: '00',
                prefixIcon: Icon(Icons.timer, size: 20),
                border: InputBorder.none,
                labelStyle: const TextStyle(
                  color: Color(0xFF757575),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}