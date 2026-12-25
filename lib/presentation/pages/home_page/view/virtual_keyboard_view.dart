import 'package:material_ui/material_ui.dart';
import '../../../contracts/mapper_view_model.dart';

class _KeyDef {
  const _KeyDef(this.id, this.label, {this.flex = 1});

  final String id;
  final String label;
  final int flex;
}

/// Teclado virtual ANSI para el modo Extendido (Teclado) de PadBind.
class VirtualKeyboardView extends StatelessWidget {
  const VirtualKeyboardView({
    super.key,
    required this.bindings,
    required this.onKeyTap,
    this.highlightedKeyId,
  });

  final List<BindingRowItem> bindings;
  final ValueChanged<String> onKeyTap;
  final String? highlightedKeyId;

  
  /// Construye un mapa { tecla_en_minusculas -> boton_del_mando }.
  Map<String, String> _buildMappedLookup() {
    final map = <String, String>{};
    for (final item in bindings) {
      if (item.isGamepadRemap) continue;
      map[item.targetLabel.toLowerCase()] = item.sourceLabel;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final mappedKeys = _buildMappedLookup();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [

        _buildLegend(context, mappedKeys.length),
        const SizedBox(height: 12),

        Expanded(
          child: Column(
            children: _rows.map((row) {
              return Expanded(
                child: Row(
                  children: row.map((keyDef) {
                    final mappedSource = mappedKeys[keyDef.id];
                    final isHighlighted =
                        highlightedKeyId?.toLowerCase() == keyDef.id;

                    return Expanded(
                      flex: keyDef.flex,
                      child: Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: _KeyCap(
                          label: keyDef.label,
                          mappedSource: mappedSource,
                          isHighlighted: isHighlighted,
                          onTap: () => onKeyTap(keyDef.id),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(BuildContext context, int count) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        _LegendDot(
          color: colors.primaryContainer, 
          label: 'Mapeada ($count)'
        ),
        const SizedBox(width: 16),

        _LegendDot(
          color: colors.surfaceContainerHighest,
          label: 'Disponible',
        ),
        const Spacer(),
        
        const Text(
          'Haz clic en una tecla para asignarla o editarla',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap({
    required this.label,
    required this.mappedSource,
    required this.isHighlighted,
    required this.onTap,
  });

  final String label;
  final String? mappedSource;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isMapped = mappedSource != null;

    final bgColor = isHighlighted
        ? colors.tertiaryContainer
        : isMapped
            ? colors.primaryContainer
            : colors.surfaceContainerHighest;

    final borderColor = isHighlighted
        ? colors.tertiary
        : isMapped
            ? colors.primary
            : colors.outlineVariant;

    final textColor =
        isMapped ? colors.onPrimaryContainer : colors.onSurfaceVariant;

    return Tooltip(
      message: isMapped ? '$label ↔ $mappedSource' : '$label (disponible)',
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: borderColor, width: isMapped ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                if (isMapped)
                  Text(
                    mappedSource!,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: textColor.withValues(alpha: 0.85),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

const List<List<_KeyDef>> _rows = [
  [
    _KeyDef('esc', 'ESC'),
    _KeyDef('f1', 'F1'),
    _KeyDef('f2', 'F2'),
    _KeyDef('f3', 'F3'),
    _KeyDef('f4', 'F4'),
    _KeyDef('f5', 'F5'),
    _KeyDef('f6', 'F6'),
    _KeyDef('f7', 'F7'),
    _KeyDef('f8', 'F8'),
    _KeyDef('f9', 'F9'),
    _KeyDef('f10', 'F10'),
    _KeyDef('f11', 'F11'),
    _KeyDef('f12', 'F12'),
  ],
  [
    _KeyDef('`', '`'),
    _KeyDef('1', '1'),
    _KeyDef('2', '2'),
    _KeyDef('3', '3'),
    _KeyDef('4', '4'),
    _KeyDef('5', '5'),
    _KeyDef('6', '6'),
    _KeyDef('7', '7'),
    _KeyDef('8', '8'),
    _KeyDef('9', '9'),
    _KeyDef('0', '0'),
    _KeyDef('-', '-'),
    _KeyDef('=', '='),
    _KeyDef('backspace', 'BKSP', flex: 2),
  ],
  [
    _KeyDef('tab', 'TAB', flex: 2),
    _KeyDef('q', 'Q'),
    _KeyDef('w', 'W'),
    _KeyDef('e', 'E'),
    _KeyDef('r', 'R'),
    _KeyDef('t', 'T'),
    _KeyDef('y', 'Y'),
    _KeyDef('u', 'U'),
    _KeyDef('i', 'I'),
    _KeyDef('o', 'O'),
    _KeyDef('p', 'P'),
    _KeyDef('[', '['),
    _KeyDef(']', ']'),
    _KeyDef('\\', '\\'),
  ],
  [
    _KeyDef('capslock', 'CAPS', flex: 2),
    _KeyDef('a', 'A'),
    _KeyDef('s', 'S'),
    _KeyDef('d', 'D'),
    _KeyDef('f', 'F'),
    _KeyDef('g', 'G'),
    _KeyDef('h', 'H'),
    _KeyDef('j', 'J'),
    _KeyDef('k', 'K'),
    _KeyDef('l', 'L'),
    _KeyDef(';', ';'),
    _KeyDef("'", "'"),
    _KeyDef('enter', 'ENTER', flex: 2),
  ],
  [
    _KeyDef('shift', 'SHIFT', flex: 2),
    _KeyDef('z', 'Z'),
    _KeyDef('x', 'X'),
    _KeyDef('c', 'C'),
    _KeyDef('v', 'V'),
    _KeyDef('b', 'B'),
    _KeyDef('n', 'N'),
    _KeyDef('m', 'M'),
    _KeyDef(',', ','),
    _KeyDef('.', '.'),
    _KeyDef('/', '/'),
    _KeyDef('rshift', 'SHIFT', flex: 2),
  ],
  [
    _KeyDef('ctrl', 'CTRL', flex: 2),
    _KeyDef('win', 'WIN'),
    _KeyDef('alt', 'ALT'),
    _KeyDef('space', 'SPACE', flex: 6),
    _KeyDef('ralt', 'ALT'),
    _KeyDef('rctrl', 'CTRL', flex: 2),
    
    _KeyDef('arrow left', '◀'),
    _KeyDef('arrow up', '▲'),
    _KeyDef('arrow down', '▼'),
    _KeyDef('arrow right', '▶'),
  ],
];