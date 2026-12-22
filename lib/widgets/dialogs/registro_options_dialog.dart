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

    // Keys para hacer scroll a cada sección
    final generoKey = GlobalKey();
    final prendaSuperiorKey = GlobalKey();
    final colorSuperiorKey = GlobalKey();
    final prendaInferiorKey = GlobalKey();
    final colorInferiorKey = GlobalKey();
    final descripcionKey = GlobalKey();

    final scrollController = ScrollController();

    void scrollToKey(GlobalKey key) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients && key.currentContext != null) {
          Scrollable.ensureVisible(
            key.currentContext!,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            alignment: 0.3,
          );
        }
      });
    }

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
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Género
                  _SectionHeader(
                    sectionKey: generoKey,
                    title: 'Género',
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _OptionButton(
                        label: 'Niña',
                        selected: genero == 'Niña',
                        onTap: () {
                          setState(() => genero = 'Niña');
                          scrollToKey(prendaSuperiorKey);
                        },
                      ),
                      _OptionButton(
                        label: 'Niño',
                        selected: genero == 'Niño',
                        onTap: () {
                          setState(() => genero = 'Niño');
                          scrollToKey(prendaSuperiorKey);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Prenda Superior
                  _SectionHeader(
                    sectionKey: prendaSuperiorKey,
                    title: 'Prenda Superior',
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _OptionButton(
                        label: 'Playera',
                        selected: prendaSuperior == 'Playera',
                        onTap: () {
                          setState(() => prendaSuperior = 'Playera');
                          scrollToKey(colorSuperiorKey);
                        },
                      ),
                      _OptionButton(
                        label: 'Suéter',
                        selected: prendaSuperior == 'Suéter',
                        onTap: () {
                          setState(() => prendaSuperior = 'Suéter');
                          scrollToKey(colorSuperiorKey);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _TextFieldSection(
                    sectionKey: colorSuperiorKey,
                    label: 'Color',
                    hint: 'Ej: Azul',
                    onChanged: (value) => colorSuperior = value,
                    onTap: () => scrollToKey(prendaInferiorKey),
                  ),
                  const SizedBox(height: 16),

                  // Prenda Inferior
                  _SectionHeader(
                    sectionKey: prendaInferiorKey,
                    title: 'Prenda Inferior',
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _OptionButton(
                        label: 'Pantalón',
                        selected: prendaInferior == 'Pantalón',
                        onTap: () {
                          setState(() => prendaInferior = 'Pantalón');
                          scrollToKey(colorInferiorKey);
                        },
                      ),
                      _OptionButton(
                        label: 'Short',
                        selected: prendaInferior == 'Short',
                        onTap: () {
                          setState(() => prendaInferior = 'Short');
                          scrollToKey(colorInferiorKey);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _TextFieldSection(
                    sectionKey: colorInferiorKey,
                    label: 'Color',
                    hint: 'Ej: Negro',
                    onChanged: (value) => colorInferior = value,
                    onTap: () => scrollToKey(descripcionKey),
                  ),
                  const SizedBox(height: 16),

                  // Descripción (opcional)
                  _TextFieldSection(
                    sectionKey: descripcionKey,
                    label: 'Descripción (opcional)',
                    hint: 'Ej: Playera de Spiderman',
                    onChanged: (value) => descripcion = value,
                    maxLines: 3,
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
              child: const Text('Cancelar'),
            ),
            NeumorphicButton(
              onPressed: () async {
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final Key? sectionKey;

  const _SectionHeader({required this.title, this.sectionKey}) : super(key: sectionKey);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Color(0xFF2E3239),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF4A90E2) : const Color(0xFFEEEEEE),
            borderRadius: BorderRadius.circular(8),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: const Color(0xFF4A90E2).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.8),
                      blurRadius: 4,
                      offset: const Offset(-2, -2),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(2, 2),
                    ),
                  ],
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF2E3239),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _TextFieldSection extends StatelessWidget {
  final String label;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onTap;
  final int maxLines;
  final Key? sectionKey;

  const _TextFieldSection({
    required this.label,
    required this.hint,
    required this.onChanged,
    this.onTap,
    this.maxLines = 1,
    this.sectionKey,
  }) : super(key: sectionKey);

  @override
  Widget build(BuildContext context) {
    return NeumorphicContainer(
      key: sectionKey,
      borderRadius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: TextField(
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: InputBorder.none,
          labelStyle: const TextStyle(color: Color(0xFF757575)),
        ),
        textCapitalization: TextCapitalization.words,
        maxLines: maxLines,
        onChanged: onChanged,
        onTap: onTap,
      ),
    );
  }
}