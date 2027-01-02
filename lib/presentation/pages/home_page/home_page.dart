import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/presentation/pages/home_page/view/compact_view.dart';
import 'package:pad_bind/presentation/pages/home_page/widgets/widgets.index.dart';
import 'package:pad_bind/presentation/widgets/controller_visual_map.dart';
import 'package:pad_bind/presentation/pages/home_page/view/virtual_keyboard_view.dart';
import 'package:window_manager/window_manager.dart';
import '../../contracts/mapper_view_model.dart';
import '../../widgets/mode_switcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.state,
    required this.callbacks,
  });

  final MapperViewState state;
  final MapperViewCallbacks callbacks;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  
  bool _isVisualOnly = false;
  
  static const Size _visualOnlySize = Size(560, 360);

  Future<void> _setVisualOnlyMode(bool enabled) async {
    setState(() => _isVisualOnly = enabled);

    if (enabled) {
      if (await windowManager.isMaximized()) {
        await windowManager.unmaximize();
      }
      // Oculta la barra de título nativa de Windows para que se vea como overlay
      await windowManager.setTitleBarStyle(
        TitleBarStyle.hidden,
        windowButtonVisibility: false,
      );
      await windowManager.setSize(_visualOnlySize);
      await windowManager.setAlwaysOnTop(true);
    } else {
      await windowManager.setAlwaysOnTop(false);
      await windowManager.setTitleBarStyle(
        TitleBarStyle.normal,
        windowButtonVisibility: true,
      );
      await windowManager.maximize();
    }
  }

  @override
  Widget build(BuildContext context) {
    
    final state = widget.state;

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (event) {
        if (event is! KeyDownEvent) return;

        final isListeningForKey =
            state.captureStatus == CaptureStatus.listeningKey ||
            state.captureStatus == CaptureStatus.listeningKeyForButton;
        if (!isListeningForKey) return;

        // Permitir cancelar con ESC en ambos modos
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          widget.callbacks.onCancelBind();
          return;
        }

        final label = event.logicalKey.keyLabel.isNotEmpty
            ? event.logicalKey.keyLabel
            : event.logicalKey.debugName ?? '';

        if (label.isNotEmpty) {
          widget.callbacks.onKeyCaptured(label.toUpperCase());
        }
      },
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: _isVisualOnly
              ? _buildVisualOnlyView(state)
              : _buildFullView(context),
        ),
      ),
    );
  }

  /// Vista limpia: solo el mando con las teclas asignadas, el perfil activo y el botón para volver.
  Widget _buildVisualOnlyView(MapperViewState state) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (_) => windowManager.startDragging(),
      child: Stack(
        children: [
          
          Center(
            child: ControllerVisualMap(
              bindings: state.bindings,
              activePressedButton: state.activePressedButton,
              quickSwitchModifierKey: state.quickSwitchModifierKey,
            ),
          ),
      
          // Badge del perfil activo (esquina superior izquierda)
          Positioned(
            bottom: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.sports_esports_outlined,
                    size: 14,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    state.activeProfileName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
      
          //: Botón para volver a mostrar todos los controles
          Positioned(
            bottom: 0,
            right: 0,
            child: ActionChip(
              avatar: const Icon(Icons.visibility, size: 16),
              label: const Text(
                'Mostrar controles',
                style: TextStyle(fontSize: 12),
              ),
              onPressed: () => _setVisualOnlyMode(false),
            ),
          ),
        ],
      ),
    );
  }

  Column _buildFullView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTopBar(context),
        const SizedBox(height: 12),

        Center(
          child: ModeSwitcher(
            currentMode: widget.state.viewMode,
            onChanged: widget.callbacks.onChangeViewMode,
          ),
        ),
        const SizedBox(height: 12),

        if (widget.state.captureStatus != CaptureStatus.idle)
          _buildCaptureBanner(context),
        const SizedBox(height: 8),

        Align(
          alignment: Alignment.centerRight,
          child: ActionChip(
            avatar: const Icon(Icons.visibility_off_outlined, size: 16),
            label: const Text(
              'Solo vista del mando',
              style: TextStyle(fontSize: 12),
            ),
            onPressed: () => _setVisualOnlyMode(true),
          ),
        ),
        const SizedBox(height: 8),

        Expanded(child: _buildActiveView(context)),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final profileLabel = widget.state.hasUnsavedChanges
        ? '${widget.state.activeProfileName} *'
        : widget.state.activeProfileName;
    
    return TopBar(
      profileLabel: profileLabel,
      activeProfileName: widget.state.activeProfileName,
      isControllerConnected: widget.state.isControllerConnected,
      connectedControllerName: widget.state.connectedControllerName,
      activePressedButton: widget.state.activePressedButton,
      isQuickSwitchEnabled: widget.state.isQuickSwitchEnabled,
      onToggleQuickSwitch: widget.callbacks.onToggleQuickSwitch,
      quickSwitchModifierKey: widget.state.quickSwitchModifierKey,
      onChangeQuickSwitchModifier: widget.callbacks.onChangeQuickSwitchModifier,
      isHidHideEnabled: widget.state.isHidHideEnabled,
      onToggleHidHide: widget.callbacks.onToggleHidHide,
      isMappingEnabled: widget.state.isMappingEnabled,
      onToggleMapping: widget.callbacks.onToggleMapping,
      rightStickMode: widget.state.rightStickMode,
      onChangeRightStickMode: widget.callbacks.onChangeRightStickMode,
      onKeyCaptured: widget.callbacks.onKeyCaptured,
      onChangeMouseSensitivity: widget.callbacks.onChangeMouseSensitivity,
      onOpenProfiles: widget.callbacks.onOpenProfiles,
      onSaveProfile: widget.callbacks.onSaveProfile,
      mouseSensitivity: widget.state.mouseSensitivity,

      availableControllers: widget.state.availableControllers,
      selectedControllerIndex: widget.state.selectedControllerIndex,
      onRefreshControllers: widget.callbacks.onRefreshControllers,
      onSelectController: widget.callbacks.onSelectController,

      precisionSensitivity: widget.state.precisionSensitivity,
      onChangePrecisionSensitivity: widget.callbacks.onChangePrecisionSensitivity,
      onTogglePrecisionMode: widget.callbacks.onTogglePrecisionMode,
      precisionTriggerKey: widget.state.precisionTriggerKey,
      onChangePrecisionTriggerKey: widget.callbacks.onChangePrecisionTriggerKey,
      isPrecisionModeEnabled: widget.state.isPrecisionModeEnabled,

      sequences: widget.state.sequences,
      onSequencesChanged: widget.callbacks.onSequencesChanged,
      profiles: widget.state.profiles,
      activeProfileId: widget.state.activeProfileId,
      onEntryTriggerChanged: widget.callbacks.onEntryTriggerChanged,

      
    );
  }

  Widget _buildCaptureBanner(BuildContext context) {
    final text = switch (widget.state.captureStatus) {
      CaptureStatus.listeningKey =>
        'Paso 1/2: Presiona una tecla en el teclado (ESC para cancelar)...',
      CaptureStatus.listeningButton =>
        'Paso 2/2: Tecla [${widget.state.pendingKeyLabel}] lista — presiona un botón en el mando...',
      CaptureStatus.listeningKeyForButton =>
        'Presiona una tecla física para [${widget.state.pendingButtonCode}] (ESC para cancelar)...',
      CaptureStatus.idle => '',
    };

    return CaptureBanner(
      text: text,
      onCancelBind: widget.callbacks.onCancelBind,
    );
  }

  Widget _buildActiveView(BuildContext context) {
    switch (widget.state.viewMode) {

      case AppViewMode.compact:
        final keyboardItems = widget.state.bindings.where((b) => !b.isGamepadRemap).toList();
        return CompactView(
          bindings: keyboardItems,
          onStartQuickBind: widget.callbacks.onStartQuickBind,
          onEditBinding: widget.callbacks.onEditBinding,
          onDeleteBinding: widget.callbacks.onDeleteBinding,
        );

      case AppViewMode.extended:
        return VirtualKeyboardView(
          bindings: widget.state.bindings,
          onKeyTap: (keyId) => widget.callbacks.onEditBinding(keyId),
        );

      case AppViewMode.visualController:
        return Column(
          children: [
            if (widget.state.captureStatus ==
                CaptureStatus.listeningKeyForButton)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Presiona una tecla física para "${widget.state.pendingButtonCode}" (Esc para cancelar)...',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            Expanded(
              child: ControllerVisualMap(
                bindings: widget.state.bindings,
                activePressedButton: widget.state.captureStatus ==
                        CaptureStatus.listeningKeyForButton
                    ? widget.state.pendingButtonCode
                    : widget.state.activePressedButton,
                quickSwitchModifierKey: widget.state.quickSwitchModifierKey,
                onTapButton: (buttonCode) =>
                    widget.callbacks.onStartButtonBind(buttonCode),
              ),
            ),
          ],
        );
    }
  }
}