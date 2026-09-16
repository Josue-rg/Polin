import 'package:flutter/material.dart';

import '../neumorphic_container.dart';
import 'error_dialog.dart';

class RegistroOptionsDialog {
  static Future<Map<String, String>?> show(
    BuildContext context,
  ) async {
    String? genero;
    String? prendaSuperior;
    String? colorSuperior;
    String? prendaInferior;
    String? colorInferior;
    String? descripcion;

    return showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: const Color(0xFFEEEEEE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.person_add, color: Color(0xFF4A90E2), size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Opciones de Registro',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E3239),
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Género
                const Text(
                  'Género',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E3239),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    NeumorphicButton(
                      onPressed: () {
                        setState(() {
                          genero = 'Niña';
                        });
                      },
                      backgroundColor: genero == 'Niña'
                          ? const Color(0xFF4A90E2)
                          : null,
                      borderRadius: 8,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text(
                        'Niña',
                        style: TextStyle(
                          color: genero == 'Niña'
                              ? Colors.white
                              : const Color(0xFF2E3239),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    NeumorphicButton(
                      onPressed: () {
                        setState(() {
                          genero = 'Niño';
                        });
                      },
                      backgroundColor: genero == 'Niño'
                          ? const Color(0xFF4A90E2)
                          : null,
                      borderRadius: 8,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text(
                        'Niño',
                        style: TextStyle(
                          color: genero == 'Niño'
                              ? Colors.white
                              : const Color(0xFF2E3239),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Prenda Superior
                const Text(
                  'Prenda Superior',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E3239),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    NeumorphicButton(
                      onPressed: () {
                        setState(() {
                          prendaSuperior = 'Playera';
                        });
                      },
                      backgroundColor: prendaSuperior == 'Playera'
                          ? const Color(0xFF4A90E2)
                          : null,
                      borderRadius: 8,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text(
                        'Playera',
                        style: TextStyle(
                          color: prendaSuperior == 'Playera'
                              ? Colors.white
                              : const Color(0xFF2E3239),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    NeumorphicButton(
                      onPressed: () {
                        setState(() {
                          prendaSuperior = 'Suéter';
                        });
                      },
                      backgroundColor: prendaSuperior == 'Suéter'
                          ? const Color(0xFF4A90E2)
                          : null,
                      borderRadius: 8,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text(
                        'Suéter',
                        style: TextStyle(
                          color: prendaSuperior == 'Suéter'
                              ? Colors.white
                              : const Color(0xFF2E3239),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                NeumorphicContainer(
                  borderRadius: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Color',
                      hintText: 'Ej: Azul',
                      border: InputBorder.none,
                      labelStyle: const TextStyle(color: Color(0xFF757575)),
                    ),
                    textCapitalization: TextCapitalization.words,
                    onChanged: (value) {
                      colorSuperior = value;
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Prenda Inferior
                const Text(
                  'Prenda Inferior',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E3239),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    NeumorphicButton(
                      onPressed: () {
                        setState(() {
                          prendaInferior = 'Pantalón';
                        });
                      },
                      backgroundColor: prendaInferior == 'Pantalón'
                          ? const Color(0xFF4A90E2)
                          : null,
                      borderRadius: 8,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text(
                        'Pantalón',
                        style: TextStyle(
                          color: prendaInferior == 'Pantalón'
                              ? Colors.white
                              : const Color(0xFF2E3239),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    NeumorphicButton(
                      onPressed: () {
                        setState(() {
                          prendaInferior = 'Short';
                        });
                      },
                      backgroundColor: prendaInferior == 'Short'
                          ? const Color(0xFF4A90E2)
                          : null,
                      borderRadius: 8,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text(
                        'Short',
                        style: TextStyle(
                          color: prendaInferior == 'Short'
                              ? Colors.white
                              : const Color(0xFF2E3239),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                NeumorphicContainer(
                  borderRadius: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Color',
                      hintText: 'Ej: Negro',
                      border: InputBorder.none,
                      labelStyle: const TextStyle(color: Color(0xFF757575)),
                    ),
                    textCapitalization: TextCapitalization.words,
                    onChanged: (value) {
                      colorInferior = value;
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // Descripción (opcional)
                NeumorphicContainer(
                  borderRadius: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Descripción (opcional)',
                      hintText: 'Ej: Playera de Spiderman',
                      border: InputBorder.none,
                      labelStyle: TextStyle(color: Color(0xFF757575)),
                    ),
                    textCapitalization: TextCapitalization.words,
                    onChanged: (value) {
                      descripcion = value;
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            NeumorphicButton(
              onPressed: () => Navigator.of(context).pop(),
              borderRadius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: const Text('Cancelar'),
            ),
            NeumorphicButton(
              onPressed: () async {
                // Recoger los campos obligatorios pendientes
                final camposFaltantes = <String>[];

                if (genero == null) {
                  camposFaltantes.add('Género');
                }
                if (prendaSuperior == null) {
                  camposFaltantes.add('Prenda Superior');
                }
                if (colorSuperior == null || colorSuperior!.isEmpty) {
                  camposFaltantes.add('Color Superior');
                }
                if (prendaInferior == null) {
                  camposFaltantes.add('Prenda Inferior');
                }
                if (colorInferior == null || colorInferior!.isEmpty) {
                  camposFaltantes.add('Color Inferior');
                }

                if (camposFaltantes.isEmpty) {
                  Navigator.of(context).pop({
                    'genero': genero!,
                    'prendaSuperior': prendaSuperior!,
                    'colorSuperior': colorSuperior!,
                    'prendaInferior': prendaInferior!,
                    'colorInferior': colorInferior!,
                    'descripcion': descripcion ?? '',
                  });
                } else {
                  await ErrorDialog.show(
                    context,
                    'Campos Requeridos',
                    'Faltan los siguientes campos:\n\n• ${camposFaltantes.join('\n• ')}\n\nLos datos son necesarios para identificar al niño.',
                  );
                }
              },
              backgroundColor: const Color(0xFF4A90E2),
              borderRadius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: const Text(
                'Registrar',
                style: TextStyle(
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
}