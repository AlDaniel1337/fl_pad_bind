import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/presentation/pages/home_page/view/compact_view.dart';
import 'package:pad_bind/presentation/widgets/confirm_action_dialog.dart';
import 'package:pad_bind/presentation/widgets/controller_visual_map.dart';
import 'package:pad_bind/presentation/widgets/custom_outline_button.dart';
import 'package:pad_bind/presentation/widgets/mouse_action_picker_dialog.dart';
import 'package:pad_bind/presentation/pages/home_page/view/virtual_keyboard_view.dart';
import '../../contracts/mapper_view_model.dart';
import '../../widgets/mode_switcher.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.state,
    required this.callbacks,
  });

  final MapperViewState state;
  final MapperViewCallbacks callbacks;

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (event) {
        if (event is! KeyDownEvent) return;
        if (state.captureStatus != CaptureStatus.listeningKey) return;

        // Permitir cancelar con ESC
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          callbacks.onCancelBind();
          return;
        }

        final label = event.logicalKey.keyLabel.isNotEmpty
            ? event.logicalKey.keyLabel
            : event.logicalKey.debugName ?? '';

        if (label.isNotEmpty) {
          callbacks.onKeyCaptured(label.toUpperCase());
        }
      },
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBar(context),
              const SizedBox(height: 12),
      
              Center(
                child: ModeSwitcher(
                  currentMode: state.viewMode,
                  onChanged: callbacks.onChangeViewMode,
                ),
              ),
              const SizedBox(height: 12),
      
              if (state.captureStatus != CaptureStatus.idle)
                _buildCaptureBanner(context),
              const SizedBox(height: 8),
      
              Expanded(child: _buildActiveView(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final profileLabel = state.hasUnsavedChanges
        ? '${state.activeProfileName} *'
        : state.activeProfileName;

    return Column(
      children: [

        Row(
          children: [
        
            //: Perfil activo (seleccion de perfil)
            ActionChip(
              avatar: const Icon(Icons.folder_outlined, size: 16),
              label: Text(profileLabel),
              onPressed: callbacks.onOpenProfiles,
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
                  message: '¿Guardar los cambios en "${state.activeProfileName}"?',
                  confirmLabel: 'Guardar',
                );
                if (ok) callbacks.onSaveProfile();
              },
            ),
            const SizedBox(width: 8),
                
            Chip(
              avatar: Icon(
                state.isControllerConnected
                    ? Icons.sports_esports
                    : Icons.sports_esports_outlined,
                size: 16,
              ),
              label: Text(
                state.activePressedButton != null
                    ? '${state.connectedControllerName} • [${state.activePressedButton}]'
                    : (state.connectedControllerName ?? 'Buscando mando...'),
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const Spacer(),

            CustomOutlineButton(
              isValueEnabled: state.isQuickSwitchEnabled,
              onPressed: () => callbacks.onToggleQuickSwitch(!state.isQuickSwitchEnabled),
              label: 'Cambio rápido',
              tooltipMessage: 'Habilita o deshabilita el cambio rápido de perfiles',
            ),
            const SizedBox(width: 8),

            if (state.isQuickSwitchEnabled) ...[
              SizedBox(
                width: 48,
                child: TextField(
                  controller: TextEditingController(text: state.quickSwitchModifierKey),
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  decoration: const InputDecoration(
                    counterText: '',
                    isDense: true,
                    hintText: '0',
                  ),
                  onSubmitted: callbacks.onChangeQuickSwitchModifier,
                ),
              ),
              const SizedBox(width: 8),
            ],

            CustomOutlineButton(
              isValueEnabled: state.isHidHideEnabled,
              onPressed: () => callbacks.onToggleHidHide(!state.isHidHideEnabled),
              label: 'HidHide',
              tooltipMessage: 'HidHide permite ocultar el dispositivo HID',
            ),
            const SizedBox(width: 8),

            CustomOutlineButton(
              isValueEnabled: state.isMappingEnabled,
              onPressed: () => callbacks.onToggleMapping(!state.isMappingEnabled),
              label: 'Mapeo',
              tooltipMessage: 'Habilita o deshabilita el mapeo de botones del mando',
            ),
            const SizedBox(width: 8),
          ],
        ),

        Row(
          children: [
                
            //: Cambiar modo del stick derecho (mouse o mapeable)
            ActionChip(
              avatar: Icon(
                state.rightStickMode == RightStickMode.mouse
                    ? Icons.mouse_outlined
                    : Icons.gamepad_outlined,
                size: 16,
              ),
              label: Text(
                state.rightStickMode == RightStickMode.mouse
                    ? 'R-Stick: Mouse'
                    : 'R-Stick: Mapeable',
                style: const TextStyle(fontSize: 12),
              ),
              onPressed: () {
                final nextMode = state.rightStickMode == RightStickMode.mouse
                    ? RightStickMode.mappable
                    : RightStickMode.mouse;
                callbacks.onChangeRightStickMode(nextMode);
              },
            ),
            const SizedBox(width: 8),

            //: Mapear mouse
            OutlinedButton.icon(
              onPressed: () async {
                final action = await MouseActionPickerDialog.show(context);
                if (action != null) callbacks.onKeyCaptured(action);
              },
              icon: const Icon(Icons.mouse_outlined),
              label: const Text('Mapear mouse'),
            ),
            const SizedBox(width: 8),
            
            //: Sensibilidad del mouse
            if (state.rightStickMode == RightStickMode.mouse)
              SizedBox(
                width: 400,
                child: Row(
                  children: [
                    const Icon(Icons.speed, size: 16),
                    const SizedBox(width: 8),
                    const Text('Sensibilidad:', style: TextStyle(fontSize: 12)),
                    Expanded(
                      child: Slider(
                        value: state.mouseSensitivity.clamp(10.0, 200.0),
                        min: 10.0,
                        max: 200.0,
                        divisions: 19,
                        label: state.mouseSensitivity.round().toString(),
                        onChanged: callbacks.onChangeMouseSensitivity,
                      ),
                    ),
                    Text(
                      state.mouseSensitivity.round().toString(),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            const SizedBox(width: 8),
          ],
        ),

      ],
    );
  }

  Widget _buildCaptureBanner(BuildContext context) {
    final text = state.captureStatus == CaptureStatus.listeningKey
      ? 'Paso 1/2: Presiona una tecla en el teclado (ESC para cancelar)...'
      : 'Paso 2/2: Tecla [${state.pendingKeyLabel}] lista — presiona un botón en el mando...';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          TextButton(
            onPressed: callbacks.onCancelBind,
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveView(BuildContext context) {
    switch (state.viewMode) {

      case AppViewMode.compact:
        final keyboardItems = state.bindings.where((b) => !b.isGamepadRemap).toList();
        return CompactView(
          bindings: keyboardItems,
          onStartQuickBind: callbacks.onStartQuickBind,
          onEditBinding: callbacks.onEditBinding,
          onDeleteBinding: callbacks.onDeleteBinding,
        );

      case AppViewMode.extended:
        return VirtualKeyboardView(
          bindings: state.bindings,
          onKeyTap: (keyId) => callbacks.onEditBinding(keyId),
        );

      case AppViewMode.visualController:
        return ControllerVisualMap(
          bindings: state.bindings,
          activePressedButton: state.activePressedButton,
          quickSwitchModifierKey: state.quickSwitchModifierKey,
          onTapButton: (buttonCode) {
            // Opcional: puedes disparar el flujo de captura o mostrar info
          },
        );
    }
  }
}