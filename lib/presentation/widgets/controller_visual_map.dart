import 'package:material_ui/material_ui.dart';
import '../contracts/mapper_view_model.dart';

/// Vista visual interactiva de un mando estilo Xbox con las teclas asignadas.
class ControllerVisualMap extends StatelessWidget {
  const ControllerVisualMap({
    super.key,
    required this.bindings,
    required this.quickSwitchModifierKey,
    this.activePressedButton,
    this.onTapButton,
  });

  final List<BindingRowItem> bindings;
  final String? activePressedButton;
  final String quickSwitchModifierKey;
  final ValueChanged<String>? onTapButton;

  /// Posiciones normalizadas (x: 0..1, y: 0..1) sobre el lienzo del mando.
  static const Map<String, ({Offset pos, String shortLabel})> _layout = {
    // Gatillos y bumpers
    'left_trigger':   (pos: Offset(0.22, 0.12), shortLabel: 'LT'),
    'left_shoulder':  (pos: Offset(0.22, 0.24), shortLabel: 'LB'),
    'right_trigger':  (pos: Offset(0.78, 0.12), shortLabel: 'RT'),
    'right_shoulder': (pos: Offset(0.78, 0.24), shortLabel: 'RB'),

    // Centro
    'back':  (pos: Offset(0.42, 0.42), shortLabel: 'VIEW'),
    'start': (pos: Offset(0.58, 0.42), shortLabel: 'MENU'),

    // Stick izquierdo
    'ls_up':    (pos: Offset(0.22, 0.36), shortLabel: 'L↑'),
    'ls_down':  (pos: Offset(0.22, 0.54), shortLabel: 'L↓'),
    'ls_left':  (pos: Offset(0.14, 0.45), shortLabel: 'L←'),
    'ls_right': (pos: Offset(0.30, 0.45), shortLabel: 'L→'),

    // Cruceta (D-Pad)
    'dpad_up':    (pos: Offset(0.35, 0.60), shortLabel: '↑'),
    'dpad_down':  (pos: Offset(0.35, 0.76), shortLabel: '↓'),
    'dpad_left':  (pos: Offset(0.29, 0.68), shortLabel: '←'),
    'dpad_right': (pos: Offset(0.41, 0.68), shortLabel: '→'),

    // Botones frontales (ABXY)
    'north': (pos: Offset(0.78, 0.36), shortLabel: 'Y'),
    'west':  (pos: Offset(0.71, 0.45), shortLabel: 'X'),
    'east':  (pos: Offset(0.85, 0.45), shortLabel: 'B'),
    'south': (pos: Offset(0.78, 0.54), shortLabel: 'A'),

    // Stick derecho
    'rs_up':    (pos: Offset(0.64, 0.60), shortLabel: 'R↑'),
    'rs_down':  (pos: Offset(0.64, 0.76), shortLabel: 'R↓'),
    'rs_left':  (pos: Offset(0.57, 0.68), shortLabel: 'R←'),
    'rs_right': (pos: Offset(0.71, 0.68), shortLabel: 'R→'),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final assignedBySource = <String, String>{
      for (final b in bindings)
        if (!b.isGamepadRemap) b.sourceLabel.toLowerCase(): b.targetLabel,
    };

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          return Stack(
            children: [
              // Silueta base del mando
              Positioned.fill(
                child: CustomPaint(
                  painter: _ControllerSilhouettePainter(
                    fillColor: scheme.surfaceContainerHighest,
                    strokeColor: scheme.outlineVariant,
                  ),
                ),
              ),
              // Botones y badges con la tecla asignada
              ..._layout.entries.map((entry) {
                final code = entry.key;
                final pos = entry.value.pos;
                final shortLabel = entry.value.shortLabel;
                final mappedKey = assignedBySource[code];
                final isPressed = activePressedButton?.toLowerCase() == code;

                return Positioned(
                  left: pos.dx * w - 26,
                  top: pos.dy * h - 18,
                  width: 52,
                  height: 36,
                  child: _ControllerNodeBadge(
                    buttonLabel: shortLabel,
                    assignedKey: mappedKey,
                    isPressed: isPressed,
                    onTap: onTapButton == null ? null : () => onTapButton!(code),
                    quickSwitchModifierKey: quickSwitchModifierKey,
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _ControllerNodeBadge extends StatelessWidget {
  const _ControllerNodeBadge({
    required this.buttonLabel,
    required this.assignedKey,
    required this.isPressed,
    required this.quickSwitchModifierKey,
    this.onTap,
  });

  final String buttonLabel;
  final String? assignedKey;
  final bool isPressed;
  final String quickSwitchModifierKey;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasBinding = assignedKey != null && assignedKey!.isNotEmpty;
    final isQuickSwitchModifier = assignedKey != null && assignedKey!.toLowerCase() == quickSwitchModifierKey.toLowerCase();

    Color bgColor = isPressed
        ? scheme.primary
        : hasBinding
            ? scheme.primaryContainer
            : scheme.surface;

    Color fgColor = isPressed
        ? scheme.onPrimary
        : hasBinding
            ? scheme.onPrimaryContainer
            : scheme.onSurfaceVariant;
    
    if(isQuickSwitchModifier){
      bgColor = Colors.yellow.shade200;
      fgColor = Colors.black;
    }

    return Tooltip(
      message: hasBinding ? '$buttonLabel → $assignedKey' : '$buttonLabel (sin asignar)',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: hasBinding ? scheme.primary : scheme.outlineVariant,
              width: isPressed ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                buttonLabel,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: fgColor,
                  height: 1.0,
                ),
              ),
              if (hasBinding)
                Text(
                  assignedKey!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8,
                    color: fgColor,
                    height: 1.1,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControllerSilhouettePainter extends CustomPainter {
  _ControllerSilhouettePainter({
    required this.fillColor,
    required this.strokeColor,
  });

  final Color fillColor;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.22, w * 0.84, h * 0.62),
      Radius.circular(h * 0.26),
    );

    final fillPaint = Paint()..color = fillColor;
    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRRect(bodyRect, fillPaint);
    canvas.drawRRect(bodyRect, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _ControllerSilhouettePainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.strokeColor != strokeColor;
  }
}