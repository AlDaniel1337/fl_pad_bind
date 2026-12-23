import 'package:material_ui/material_ui.dart';

class MouseActionPickerDialog extends StatelessWidget {
  const MouseActionPickerDialog({super.key});

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const MouseActionPickerDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Seleccionar acción de Mouse'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Clics', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _actionChip(context, 'Clic Izq', 'MOUSE_LEFT'),
                _actionChip(context, 'Clic Der', 'MOUSE_RIGHT'),
                _actionChip(context, 'Clic Medio', 'MOUSE_MIDDLE'),
                _actionChip(context, 'Rueda ↑', 'WHEEL_UP'),
                _actionChip(context, 'Rueda ↓', 'WHEEL_DOWN'),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Movimiento del cursor',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Center(
              child: Column(
                children: [
                  _dirButton(context, Icons.arrow_upward, 'MOUSE_UP'),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _dirButton(context, Icons.arrow_back, 'MOUSE_LEFT_MOVE'),
                      const SizedBox(width: 48),
                      _dirButton(context, Icons.arrow_forward, 'MOUSE_RIGHT_MOVE'),
                    ],
                  ),
                  _dirButton(context, Icons.arrow_downward, 'MOUSE_DOWN'),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }

  Widget _actionChip(BuildContext context, String label, String value) {
    return ActionChip(
      label: Text(label),
      onPressed: () => Navigator.of(context).pop(value),
    );
  }

  Widget _dirButton(BuildContext context, IconData icon, String value) {
    return IconButton.filledTonal(
      onPressed: () => Navigator.of(context).pop(value),
      icon: Icon(icon),
    );
  }
}