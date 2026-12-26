import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/presentation/contracts/mapper_view_model.dart';
import 'package:pad_bind/presentation/widgets/confirm_action_dialog.dart';
import 'package:pad_bind/presentation/widgets/custom_outline_button.dart';
import 'package:pad_bind/presentation/widgets/mouse_action_picker_dialog.dart';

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

          //: Botón de cambio rápido de perfiles
          CustomOutlineButton(
            isValueEnabled: isQuickSwitchEnabled,
            onPressed: () => onToggleQuickSwitch(!isQuickSwitchEnabled),
            label: 'Cambio rápido',
            tooltipMessage: 'Habilita o deshabilita el cambio rápido de perfiles',
          ),
          const SizedBox(width: 8),

          if (isQuickSwitchEnabled) ...[
            SizedBox(
              width: 48,
              child: TextField(
                controller: TextEditingController(text: quickSwitchModifierKey),
                textAlign: TextAlign.center,
                maxLength: 1,
                decoration: const InputDecoration(
                  counterText: '',
                  isDense: true,
                  hintText: '0',
                ),
                onSubmitted: onChangeQuickSwitchModifier,
              ),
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
              width: 400,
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
          const SizedBox(width: 8),
        ],
      );
  }

}