import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/data/models/button_sequence_model.dart';
import 'package:pad_bind/data/models/entry_trigger_model.dart';
import 'package:pad_bind/presentation/widgets/sequences_dialog/sequences_dialog.dart';
import '../../data/models/controller_profile_model.dart';

class AdvancedSettingsDialog extends StatefulWidget {
  const AdvancedSettingsDialog({
    super.key,
    required this.profiles,
    required this.activeProfileId,
    required this.sequences,
    required this.isPrecisionModeEnabled,
    required this.precisionTriggerKey,
    required this.precisionSensitivity,
    required this.isQuickSwitchEnabled,
    required this.quickSwitchModifierKey,
    required this.onSequencesChanged,
    required this.onEntryTriggerChanged,
    required this.onTogglePrecisionMode,
    required this.onChangePrecisionTriggerKey,
    required this.onChangePrecisionSensitivity,
    required this.onToggleQuickSwitch,
    required this.onChangeQuickSwitchModifier,
  });

  final List<ControllerProfileModel> profiles;
  final String activeProfileId;
  final List<ButtonSequenceModel> sequences;
  final bool isPrecisionModeEnabled;
  final String precisionTriggerKey;
  final double precisionSensitivity;
  final bool isQuickSwitchEnabled;
  final String quickSwitchModifierKey;

  final ValueChanged<List<ButtonSequenceModel>> onSequencesChanged;
  final void Function(String profileId, EntryTriggerModel? trigger)
      onEntryTriggerChanged;
  final ValueChanged<bool> onTogglePrecisionMode;
  final ValueChanged<String> onChangePrecisionTriggerKey;
  final ValueChanged<double> onChangePrecisionSensitivity;
  final ValueChanged<bool> onToggleQuickSwitch;
  final ValueChanged<String> onChangeQuickSwitchModifier;

  static Future<void> show(BuildContext context, AdvancedSettingsDialog dialog) {
    return showDialog<void>(context: context, builder: (_) => dialog);
  }

  @override
  State<AdvancedSettingsDialog> createState() => _AdvancedSettingsDialogState();
}

class _AdvancedSettingsDialogState extends State<AdvancedSettingsDialog> {
  static const _targetOptions = [
    'mouse_left',
    'mouse_right',
    'mouse_middle',
    'space',
    'shift',
    'ctrl',
    'alt',
    'e',
    'q',
    'f',
  ];

  String? _conflictError;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: AlertDialog(
        title: const Text('Configuraciones avanzadas'),
        content: SizedBox(
          width: 520,
          height: 440,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.repeat, size: 18), text: 'Secuencias'),
                  Tab(icon: Icon(Icons.touch_app, size: 18), text: 'Acceso'),
                  Tab(icon: Icon(Icons.tune, size: 18), text: 'Precisión'),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    // Tab 1: Secuencias (puedes reutilizar el cuerpo de SequencesDialog)
                    Center(
                      child: FilledButton.tonalIcon(
                        icon: const Icon(Icons.edit_note),
                        label: const Text('Gestionar secuencias cíclicas'),
                        onPressed: () async {
                          final updated = await SequencesDialog.show(
                            context,
                            widget.sequences,
                          );
                          if (updated != null) {
                            widget.onSequencesChanged(updated);
                          }
                        },
                      ),
                    ),
                    // Tab 2: Acceso rápido por repetición continua
                    _buildEntryTriggersTab(),
                    // Tab 3: Modo preciso y cambio rápido
                    _buildPrecisionTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Listo'),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryTriggersTab() {
    final active = widget.profiles
        .where((p) => p.id == widget.activeProfileId)
        .firstOrNull;
    if (active == null) return const SizedBox.shrink();

    final rule = active.entryTrigger ?? const EntryTriggerModel();

    void tryUpdate(EntryTriggerModel next) {
      // Validación: ningún otro perfil puede tener la misma (targetKey, requiredCount)
      final conflict = next.isEnabled
          ? widget.profiles
              .where((p) => p.id != active.id)
              .where((p) {
                final r = p.entryTrigger;
                return r != null &&
                    r.isEnabled &&
                    r.targetKey == next.targetKey &&
                    r.requiredCount == next.requiredCount;
              })
              .firstOrNull
          : null;

      if (conflict != null) {
        setState(() {
          _conflictError =
              'Ya usada por "${conflict.name}" (${next.targetKey} × ${next.requiredCount}).';
        });
        return;
      }

      setState(() => _conflictError = null);
      widget.onEntryTriggerChanged(active.id, next);
    }

    return ListView(
      children: [
        SwitchListTile(
          title: Text('Activar acceso rápido para "${active.name}"'),
          subtitle: const Text(
            'Si ya estás en este perfil, se ignoran los toques.',
            style: TextStyle(fontSize: 12),
          ),
          value: rule.isEnabled,
          onChanged: (v) => tryUpdate(
            EntryTriggerModel(
              isEnabled: v,
              targetKey: rule.targetKey,
              requiredCount: rule.requiredCount,
              windowMs: rule.windowMs,
            ),
          ),
        ),
        if (_conflictError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _conflictError!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _targetOptions.contains(rule.targetKey)
              ? rule.targetKey
              : _targetOptions.first,
          decoration: const InputDecoration(
            isDense: true,
            labelText: 'Tecla o clic',
            border: OutlineInputBorder(),
          ),
          items: _targetOptions
              .map((k) => DropdownMenuItem(value: k, child: Text(k)))
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            tryUpdate(
              EntryTriggerModel(
                isEnabled: rule.isEnabled,
                targetKey: v,
                requiredCount: rule.requiredCount,
                windowMs: rule.windowMs,
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text('Repeticiones continuas: ${rule.requiredCount}'),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: rule.requiredCount > 2
                  ? () => tryUpdate(
                        EntryTriggerModel(
                          isEnabled: rule.isEnabled,
                          targetKey: rule.targetKey,
                          requiredCount: rule.requiredCount - 1,
                          windowMs: rule.windowMs,
                        ),
                      )
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: rule.requiredCount < 6
                  ? () => tryUpdate(
                        EntryTriggerModel(
                          isEnabled: rule.isEnabled,
                          targetKey: rule.targetKey,
                          requiredCount: rule.requiredCount + 1,
                          windowMs: rule.windowMs,
                        ),
                      )
                  : null,
            ),
          ],
        ),
        Row(
          children: [
            Text('Margen: ${rule.windowMs} ms'),
            Expanded(
              child: Slider(
                value: rule.windowMs.clamp(200, 1500).toDouble(),
                min: 200,
                max: 1500,
                divisions: 13,
                label: '${rule.windowMs} ms',
                onChanged: (v) => tryUpdate(
                  EntryTriggerModel(
                    isEnabled: rule.isEnabled,
                    targetKey: rule.targetKey,
                    requiredCount: rule.requiredCount,
                    windowMs: v.round(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPrecisionTab() {
    return ListView(
      children: [
        SwitchListTile(
          title: const Text('Cambio rápido de perfil'),
          value: widget.isQuickSwitchEnabled,
          onChanged: widget.onToggleQuickSwitch,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: TextEditingController(text: widget.quickSwitchModifierKey),
            decoration: const InputDecoration(
              isDense: true,
              labelText: 'Tecla modificadora de cambio rápido',
              border: OutlineInputBorder(),
            ),
            onSubmitted: widget.onChangeQuickSwitchModifier,
          ),
        ),
        const Divider(height: 24),
        SwitchListTile(
          title: const Text('Modo de precisión del mouse'),
          value: widget.isPrecisionModeEnabled,
          onChanged: widget.onTogglePrecisionMode,
        ),
        if (widget.isPrecisionModeEnabled) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: TextEditingController(text: widget.precisionTriggerKey),
              decoration: const InputDecoration(
                isDense: true,
                labelText: 'Tecla que activa precisión (mantener)',
                border: OutlineInputBorder(),
              ),
              onSubmitted: widget.onChangePrecisionTriggerKey,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(width: 16),
              Text('Sensibilidad: ${widget.precisionSensitivity.round()}'),
              Expanded(
                child: Slider(
                  value: widget.precisionSensitivity.clamp(5.0, 50.0),
                  min: 5.0,
                  max: 50.0,
                  divisions: 9,
                  onChanged: widget.onChangePrecisionSensitivity,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}