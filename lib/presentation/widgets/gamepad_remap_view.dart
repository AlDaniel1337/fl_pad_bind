import 'package:material_ui/material_ui.dart';
import '../contracts/mapper_view_model.dart';

class _GamepadButtonDef {
  const _GamepadButtonDef(this.code, this.label, this.group);

  final String code;
  final String label;
  final String group;
}

/// Vista dedicada al tercer modo: re-mapeo de mando físico -> mando virtual (ViGEmBus).
class GamepadRemapView extends StatelessWidget {
  const GamepadRemapView({
    super.key,
    required this.bindings,
    required this.onSelectSourceButton,
    required this.onDeleteBinding,
    this.isVirtualPadReady = false,
  });

  final List<BindingRowItem> bindings;
  final ValueChanged<String> onSelectSourceButton;
  final ValueChanged<String> onDeleteBinding;
  final bool isVirtualPadReady;

  static const List<_GamepadButtonDef> _buttons = [
    _GamepadButtonDef('north', 'Y (Norte)', 'Frontales'),
    _GamepadButtonDef('south', 'A (Sur)', 'Frontales'),
    _GamepadButtonDef('west', 'X (Oeste)', 'Frontales'),
    _GamepadButtonDef('east', 'B (Este)', 'Frontales'),
    _GamepadButtonDef('left_shoulder', 'LB', 'Superiores'),
    _GamepadButtonDef('right_shoulder', 'RB', 'Superiores'),
    _GamepadButtonDef('left_trigger', 'LT', 'Superiores'),
    _GamepadButtonDef('right_trigger', 'RT', 'Superiores'),
    _GamepadButtonDef('dpad_up', 'D-Pad ↑', 'D-Pad'),
    _GamepadButtonDef('dpad_down', 'D-Pad ↓', 'D-Pad'),
    _GamepadButtonDef('dpad_left', 'D-Pad ←', 'D-Pad'),
    _GamepadButtonDef('dpad_right', 'D-Pad →', 'D-Pad'),
    _GamepadButtonDef('left_stick_click', 'L3', 'Sticks'),
    _GamepadButtonDef('right_stick_click', 'R3', 'Sticks'),
    _GamepadButtonDef('back', 'View / Back', 'Sistema'),
    _GamepadButtonDef('start', 'Menu / Start', 'Sistema'),
  ];

  Map<String, BindingRowItem> _buildRemapLookup() {
    final map = <String, BindingRowItem>{};
    for (final item in bindings) {
      if (!item.isGamepadRemap) continue;
      map[item.sourceLabel.toLowerCase()] = item;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final remapLookup = _buildRemapLookup();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildStatusBanner(context),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.1,
            ),
            itemCount: _buttons.length,
            itemBuilder: (context, index) {
              final def = _buttons[index];
              final existing = remapLookup[def.code];

              return _GamepadButtonCard(
                label: def.label,
                group: def.group,
                remappedTarget: existing?.targetLabel,
                onTap: () => onSelectSourceButton(def.code),
                onDelete: existing != null
                    ? () => onDeleteBinding(existing.id)
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBanner(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bgColor =
        isVirtualPadReady ? colors.primaryContainer : colors.surfaceContainerHighest;
    final textColor =
        isVirtualPadReady ? colors.onPrimaryContainer : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isVirtualPadReady ? colors.primary : colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isVirtualPadReady
                ? Icons.sports_esports
                : Icons.sports_esports_outlined,
            size: 18,
            color: textColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isVirtualPadReady
                  ? 'Mando virtual activo (ViGEmBus). Haz clic en un botón físico para re-mapearlo.'
                  : 'Mando virtual en espera (vista previa). Haz clic en un botón físico para definir su reemplazo.',
              style: TextStyle(fontSize: 12.5, color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _GamepadButtonCard extends StatelessWidget {
  const _GamepadButtonCard({
    required this.label,
    required this.group,
    required this.remappedTarget,
    required this.onTap,
    this.onDelete,
  });

  final String label;
  final String group;
  final String? remappedTarget;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isRemapped = remappedTarget != null;

    return Material(
      color: isRemapped
          ? colors.secondaryContainer
          : colors.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isRemapped ? colors.secondary : colors.outlineVariant,
          width: isRemapped ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: isRemapped
                            ? colors.onSecondaryContainer
                            : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isRemapped ? '→ $remappedTarget' : group,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isRemapped ? FontWeight.w600 : FontWeight.w400,
                        color: isRemapped
                            ? colors.onSecondaryContainer
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Restaurar botón original',
                  icon: Icon(
                    Icons.close,
                    size: 16,
                    color: colors.error,
                  ),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}