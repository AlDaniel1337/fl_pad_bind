import 'package:material_ui/material_ui.dart';

class PrecisionTab extends StatelessWidget {
  const PrecisionTab({
    super.key,
    required this.isQuickSwitchEnabled,
    required this.quickSwitchModifierKey,
    required this.isPrecisionModeEnabled,
    required this.precisionTriggerKey,
    required this.precisionSensitivity,
    required this.onToggleQuickSwitch,
    required this.onChangeQuickSwitchModifier,
    required this.onTogglePrecisionMode,
    required this.onChangePrecisionTriggerKey,
    required this.onChangePrecisionSensitivity,
  });

  final bool isQuickSwitchEnabled;
  final String quickSwitchModifierKey;
  final bool isPrecisionModeEnabled;
  final String precisionTriggerKey;
  final double precisionSensitivity;

  final ValueChanged<bool> onToggleQuickSwitch;
  final ValueChanged<String> onChangeQuickSwitchModifier;
  final ValueChanged<bool> onTogglePrecisionMode;
  final ValueChanged<String> onChangePrecisionTriggerKey;
  final ValueChanged<double> onChangePrecisionSensitivity;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Cambio rápido de perfil'),
          value: isQuickSwitchEnabled,
          onChanged: onToggleQuickSwitch,
        ),
        TextField(
          controller: TextEditingController(text: quickSwitchModifierKey),
          decoration: InputDecoration(
            isDense: true,
            labelText: 'Tecla modificadora de cambio rápido',
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onSubmitted: onChangeQuickSwitchModifier,
        ),
        const Divider(height: 28),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Modo de precisión del mouse'),
          value: isPrecisionModeEnabled,
          onChanged: onTogglePrecisionMode,
        ),
        if (isPrecisionModeEnabled) ...[
          TextField(
            controller: TextEditingController(text: precisionTriggerKey),
            decoration: InputDecoration(
              isDense: true,
              labelText: 'Tecla que activa precisión (mantener)',
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onSubmitted: onChangePrecisionTriggerKey,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('Sensibilidad: ${precisionSensitivity.round()}'),
              Expanded(
                child: Slider(
                  value: precisionSensitivity.clamp(5.0, 50.0),
                  min: 5.0,
                  max: 50.0,
                  divisions: 9,
                  onChanged: onChangePrecisionSensitivity,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}