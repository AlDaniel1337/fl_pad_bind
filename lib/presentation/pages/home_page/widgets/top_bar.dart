import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/presentation/contracts/mapper_view_model.dart';
import 'package:pad_bind/data/models/button_sequence_model.dart';
import 'package:pad_bind/presentation/widgets/confirm_action_dialog.dart';
import 'package:pad_bind/presentation/widgets/custom_outline_button.dart';
import 'package:pad_bind/presentation/widgets/mouse_action_picker_dialog.dart';
import 'package:pad_bind/presentation/widgets/sequences_dialog/sequences_dialog.dart';

class TopBar extends StatelessWidget {

  final String profileLabel;
  final String activeProfileName;
  final bool isControllerConnected;
  final String? connectedControllerName;
  final String? activePressedButton;
  final bool isQuickSwitchEnabled;
  final ValueChanged<bool> onToggleQuickSwitch;
  final String quickSwitchModifierKey;
  final ValueChanged<String> onChangeQuickSwitchModifier;
  final bool isHidHideEnabled;
  final ValueChanged<bool> onToggleHidHide;
  final bool isMappingEnabled;
  final ValueChanged<bool> onToggleMapping;
  final RightStickMode rightStickMode;
  final ValueChanged<RightStickMode> onChangeRightStickMode;
  final ValueChanged<String> onKeyCaptured;
  final ValueChanged<double> onChangeMouseSensitivity;
  final VoidCallback onOpenProfiles;
  final VoidCallback onSaveProfile;
  final double mouseSensitivity;

  final List<({int index, String name})>availableControllers;
  final int? selectedControllerIndex;
  final VoidCallback onRefreshControllers;
  final ValueChanged<int> onSelectController;

  final double precisionSensitivity;
  final ValueChanged<double> onChangePrecisionSensitivity;
  final ValueChanged<bool>? onTogglePrecisionMode;
  final String precisionTriggerKey;
  final bool isPrecisionModeEnabled;
  final ValueChanged<String> onChangePrecisionTriggerKey;

  final ValueChanged<List<ButtonSequenceModel>> onSequencesChanged;
  final List<ButtonSequenceModel> sequences;
   
  const TopBar({
    super.key,
    required this.profileLabel,
    required this.activeProfileName,
    required this.isControllerConnected,
    this.connectedControllerName,
    this.activePressedButton,
    required this.isQuickSwitchEnabled,
    required this.onToggleQuickSwitch,
    required this.quickSwitchModifierKey,
    required this.onChangeQuickSwitchModifier,
    required this.isHidHideEnabled,
    required this.onToggleHidHide,
    required this.isMappingEnabled,
    required this.onToggleMapping,
    required this.rightStickMode,
    required this.onChangeRightStickMode,
    required this.onKeyCaptured,
    required this.onChangeMouseSensitivity,
    required this.onOpenProfiles,
    required this.mouseSensitivity,
    required this.onSaveProfile,

    required this.availableControllers,
    required this.selectedControllerIndex,
    required this.onRefreshControllers,
    required this.onSelectController,
    
    required this.precisionSensitivity,
    required this.onChangePrecisionSensitivity,
    required this.onTogglePrecisionMode,
    required this.precisionTriggerKey,
    required this.onChangePrecisionTriggerKey,
    required this.isPrecisionModeEnabled,
    required this.sequences,
    required this.onSequencesChanged,
  });
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFirstRow(context),
        _buildSecondRow(context),
      ],
    );
  }

  Row _buildFirstRow(BuildContext context) {
    return Row(
        children: [
      
          //: Perfil activo (seleccion de perfil)
          ActionChip(
            avatar: const Icon(Icons.folder_outlined, size: 16),
            label: Text(profileLabel),
            onPressed: onOpenProfiles,
          ),
          const SizedBox(width: 8),
      
          //: Guardar perfil
          IconButton(
            tooltip: 'Guardar perfil',
            icon: const Icon(Icons.save_outlined),
            onPressed: () async {
              final ok = await showConfirmActionDialog(
                context,
                title: 'Guardar perfil',
                message: '¿Guardar los cambios en "$activeProfileName"?',
                confirmLabel: 'Guardar',
              );
              if (ok) onSaveProfile();
            },
          ),
          const SizedBox(width: 8),
          
          //: Estado del controlador conectado
          Chip(
            avatar: Icon(
              isControllerConnected
                  ? Icons.sports_esports
                  : Icons.sports_esports_outlined,
              size: 16,
            ),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<int>(
                  value: availableControllers.any(
                          (c) => c.index == selectedControllerIndex)
                      ? selectedControllerIndex
                      : null,
                  hint: const Text( 'Sin mando',
                    style: TextStyle(fontSize: 12),
                  ),
                  isDense: true,
                  underline: const SizedBox(),
                  items: availableControllers
                      .map(
                        (c) => DropdownMenuItem<int>(
                          value: c.index,
                          child: Text(
                            c.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (idx) {
                    if (idx != null) onSelectController(idx);
                  },
                ),

                Text(
                  activePressedButton != null
                      ? ' • [$activePressedButton]'
                      : '',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          
          IconButton(
            tooltip: 'Recargar mandos',
            icon: const Icon(Icons.refresh, size: 18),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onRefreshControllers,
          ),
          const Spacer(),

          IconButton(
            tooltip: 'Secuencias cíclicas',
            icon: const Icon(Icons.repeat, size: 18),
            onPressed: () async {
              final updated = await SequencesDialog.show(context, sequences);
              if (updated != null) onSequencesChanged(updated);
            },
          ),

          //: Botón de modo preciso
          CustomOutlineButton(
              isValueEnabled: isPrecisionModeEnabled,
              onPressed: () => onTogglePrecisionMode == null 
                ? {} 
                : onTogglePrecisionMode!(!isPrecisionModeEnabled),
              label: 'Modo preciso',
              tooltipMessage: 'Activa o desactiva el modo preciso',
            ),
          SizedBox(
            child: Row(
              children: [
                if (isPrecisionModeEnabled) ...[
                  const SizedBox(width: 8),
                  _keyboardKeyBox(
                    key: precisionTriggerKey,
                    onSubmitted: onChangePrecisionTriggerKey,
                    label: 'Tecla',
                    hint: 'alt',
                  ),
                ],
                const SizedBox(width: 8),
              ],
            ),
          ),

          //: Botón de cambio rápido de perfiles
          CustomOutlineButton(
            isValueEnabled: isQuickSwitchEnabled,
            onPressed: () => onToggleQuickSwitch(!isQuickSwitchEnabled),
            label: 'Cambio rápido',
            tooltipMessage: 'Habilita o deshabilita el cambio rápido de perfiles',
          ),
          const SizedBox(width: 8),

          if (isQuickSwitchEnabled) ...[
            _keyboardKeyBox(
              key: quickSwitchModifierKey,
              onSubmitted: onChangeQuickSwitchModifier,
              label: 'Tecla',
              hint: '0',
            ),
            const SizedBox(width: 8),
          ],

          //: Botón de HidHide
          CustomOutlineButton(
            isValueEnabled: isHidHideEnabled,
            onPressed: () => onToggleHidHide(!isHidHideEnabled),
            label: 'HidHide',
            tooltipMessage: 'HidHide permite ocultar el dispositivo HID',
          ),
          const SizedBox(width: 8),

          //: Botón de mapeo de botones del mando
          CustomOutlineButton(
            isValueEnabled: isMappingEnabled,
            onPressed: () => onToggleMapping(!isMappingEnabled),
            label: 'Mapeo',
            tooltipMessage: 'Habilita o deshabilita el mapeo de botones del mando',
          ),
          const SizedBox(width: 8),
        ],
      );
  }

  
  Row _buildSecondRow(BuildContext context) {
    return Row(
        children: [
              
          //: Cambiar modo del stick derecho (mouse o mapeable)
          ActionChip(
            avatar: Icon(
              rightStickMode == RightStickMode.mouse
                  ? Icons.mouse_outlined
                  : Icons.gamepad_outlined,
              size: 16,
            ),
            label: Text(
              rightStickMode == RightStickMode.mouse
                  ? 'R-Stick: Mouse'
                  : 'R-Stick: Mapeable',
              style: const TextStyle(fontSize: 12),
            ),
            onPressed: () {
              final nextMode = rightStickMode == RightStickMode.mouse
                  ? RightStickMode.mappable
                  : RightStickMode.mouse;
              onChangeRightStickMode(nextMode);
            },
          ),
          const SizedBox(width: 8),

          //: Mapear mouse
          OutlinedButton.icon(
            onPressed: () async {
              final action = await MouseActionPickerDialog.show(context);
              if (action != null) onKeyCaptured(action);
            },
            icon: const Icon(Icons.mouse_outlined),
            label: const Text('Mapear mouse'),
          ),
          const SizedBox(width: 8),
          
          //: Sensibilidad del mouse
          if (rightStickMode == RightStickMode.mouse)
            SizedBox(
              width: 300,
              child: Row(
                children: [
                  const Icon(Icons.speed, size: 16),
                  const SizedBox(width: 8),
                  const Text('Sensibilidad:', style: TextStyle(fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: mouseSensitivity.clamp(10.0, 200.0),
                      min: 10.0,
                      max: 200.0,
                      divisions: 19,
                      label: mouseSensitivity.round().toString(),
                      onChanged: onChangeMouseSensitivity,
                    ),
                  ),
                  Text(
                    mouseSensitivity.round().toString(),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          const Spacer(),
          
          //: Sensibilidad del mouse en modo preciso
          if (rightStickMode == RightStickMode.mouse) ...[
            if (isPrecisionModeEnabled) _precisionModeSlider(),
          ],
          const SizedBox(width: 8),
        ],
      );
  }

  SizedBox _keyboardKeyBox({
    required String key,
    required ValueChanged<String> onSubmitted,
    required String label,
    required String hint,
  }) {
    return SizedBox(
      width: 72,
      child: TextField(
        controller: TextEditingController(text: key),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          isDense: true,
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: onSubmitted,
      ),
    );
  }

  SizedBox _precisionModeSlider() {
    return SizedBox(
      width: 300,
      child: Row(
        children: [
          const Icon(Icons.slow_motion_video, size: 16),
          const SizedBox(width: 8),
          const Text('Precisión:', style: TextStyle(fontSize: 12)),
          Expanded(
            child: Slider(
              value: precisionSensitivity.clamp(5.0, 50.0),
              min: 5.0,
              max: 50.0,
              divisions: 9,
              label: precisionSensitivity.round().toString(),
              onChanged: onChangePrecisionSensitivity,
            ),
          ),
          Text(
            precisionSensitivity.round().toString(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

}