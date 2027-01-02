import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/data/models/button_sequence_model.dart';
import 'package:pad_bind/data/models/controller_profile_model.dart';
import 'package:pad_bind/data/models/entry_trigger_model.dart';
import 'package:pad_bind/presentation/widgets/sequences_dialog/sequences_tab.dart';

import 'components/entry_trigger_tab.dart';
import 'components/precision_tab.dart';

class AdvancedSettingsDialog extends StatefulWidget {
  const AdvancedSettingsDialog({
    super.key,
    required this.profiles,
    required this.activeProfileId,
    required this.initialSequences,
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
  final List<ButtonSequenceModel> initialSequences;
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

  static Future<void> show(
    BuildContext context,
    AdvancedSettingsDialog dialog,
  ) {
    return showDialog<void>(context: context, builder: (_) => dialog);
  }

  @override
  State<AdvancedSettingsDialog> createState() => _AdvancedSettingsDialogState();
}

class _AdvancedSettingsDialogState extends State<AdvancedSettingsDialog> {
  late List<ButtonSequenceModel> _sequences;
  late List<ControllerProfileModel> _profiles;

  late bool _isQuickSwitchEnabled;
  late String _quickSwitchModifierKey;
  late bool _isPrecisionModeEnabled;
  late String _precisionTriggerKey;
  late double _precisionSensitivity;

  @override
  void initState() {
    super.initState();
    _sequences = List<ButtonSequenceModel>.from(widget.initialSequences);
    _profiles = List<ControllerProfileModel>.from(widget.profiles);

    _isQuickSwitchEnabled = widget.isQuickSwitchEnabled;
    _quickSwitchModifierKey = widget.quickSwitchModifierKey;
    _isPrecisionModeEnabled = widget.isPrecisionModeEnabled;
    _precisionTriggerKey = widget.precisionTriggerKey;
    _precisionSensitivity = widget.precisionSensitivity;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return DefaultTabController(
      length: 3,
      child: AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.tune, color: colors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configuraciones avanzadas',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Secuencias, acceso rápido y precisión',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 550,
          height: 480,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.repeat, size: 18), text: 'Secuencias'),
                  Tab(icon: Icon(Icons.touch_app, size: 18), text: 'Acceso'),
                  Tab(icon: Icon(Icons.tune, size: 18), text: 'Precisión'),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TabBarView(
                  children: [
                    SequencesTab(
                      sequences: _sequences,
                      onChanged: (next) => setState(() => _sequences = next),
                    ),
                    EntryTriggerTab(
                      profiles: _profiles,
                      activeProfileId: widget.activeProfileId,
                      onEntryTriggerChanged: (profileId, trigger) {
                        // Actualiza la copia local para que el switch/slider responda al instante
                        setState(() {
                          _profiles = _profiles.map((p) {
                            if (p.id != profileId) return p;
                            return ControllerProfileModel(
                              id: p.id,
                              name: p.name,
                              schemaVersion: p.schemaVersion,
                              rightStickMode: p.rightStickMode,
                              mouseSensitivity: p.mouseSensitivity,
                              isHidHideEnabled: p.isHidHideEnabled,
                              quickSwitchKey: p.quickSwitchKey,
                              bindings: p.bindings,
                              isPrecisionModeEnabled: p.isPrecisionModeEnabled,
                              precisionTriggerKey: p.precisionTriggerKey,
                              precisionSensitivity: p.precisionSensitivity,
                              sequences: p.sequences,
                              entryTrigger: trigger,
                            );
                          }).toList();
                        });
                        widget.onEntryTriggerChanged(profileId, trigger);
                      },
                    ),
                    PrecisionTab(
                      isQuickSwitchEnabled: _isQuickSwitchEnabled,
                      quickSwitchModifierKey: _quickSwitchModifierKey,
                      isPrecisionModeEnabled: _isPrecisionModeEnabled,
                      precisionTriggerKey: _precisionTriggerKey,
                      precisionSensitivity: _precisionSensitivity,
                      onToggleQuickSwitch: (v) {
                        setState(() => _isQuickSwitchEnabled = v);
                        widget.onToggleQuickSwitch(v);
                      },
                      onChangeQuickSwitchModifier: (v) {
                        setState(() => _quickSwitchModifierKey = v);
                        widget.onChangeQuickSwitchModifier(v);
                      },
                      onTogglePrecisionMode: (v) {
                        setState(() => _isPrecisionModeEnabled = v);
                        widget.onTogglePrecisionMode(v);
                      },
                      onChangePrecisionTriggerKey: (v) {
                        setState(() => _precisionTriggerKey = v);
                        widget.onChangePrecisionTriggerKey(v);
                      },
                      onChangePrecisionSensitivity: (v) {
                        setState(() => _precisionSensitivity = v);
                        widget.onChangePrecisionSensitivity(v);
                      },
                    ),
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
          FilledButton.icon(
            onPressed: () {
              widget.onSequencesChanged(_sequences);
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Guardar cambios'),
          ),
        ],
      ),
    );
  }
}