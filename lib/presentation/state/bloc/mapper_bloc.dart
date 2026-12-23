
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/sdl2_input_ds.dart';
import '../../../data/datasources/win32_send_input_ds.dart';
import '../../contracts/mapper_view_model.dart';
import 'mapper_event.dart';
import 'mapper_state.dart';

class MapperBloc extends Bloc<MapperEvent, MapperBlocState> {
  MapperBloc({
    Sdl2InputDataSource? sdlInput,
    Win32SendInputDataSource? sendInput,
  })  : _sdlInput = sdlInput ?? Sdl2InputDataSource(),
        _sendInput = sendInput ?? Win32SendInputDataSource(),
        super(
          const MapperBlocState(
            viewState: MapperViewState(
              activeProfileName: 'Shooter Genérico',
              connectedControllerName: 'Xbox Wireless Controller (Demo)',
              bindings: [
                BindingRowItem(
                  id: 'b_jump',
                  sourceLabel: 'south',
                  targetLabel: 'SPACE',
                  isGamepadRemap: false,
                ),
                BindingRowItem(
                  id: 'b_dodge_swap',
                  sourceLabel: 'west',
                  targetLabel: 'Y (Norte)',
                  isGamepadRemap: true,
                ),
              ],
            ),
          ),
        ) {
    on<ViewModeChanged>(_onViewModeChanged);
    on<MappingToggled>(_onMappingToggled);
    on<HidHideToggled>(_onHidHideToggled);
    on<QuickBindStarted>(_onQuickBindStarted);
    on<BindCancelled>(_onBindCancelled);
    on<BindingDeleted>(_onBindingDeleted);
    on<ProfileSaved>(_onProfileSaved);
    on<GamepadPolled>(_onGamepadPolled);
    on<KeyCaptured>(_onKeyCaptured);

    _startPolling();
  }

  final Sdl2InputDataSource _sdlInput;
  final Win32SendInputDataSource _sendInput;
  final Map<String, List<String>> _activeHeldKeys = {};

  Timer? _pollTimer;

  /// Estado previo del mando para detectar transiciones.
  Set<String> _previousPressedButtons = {};

  void _startPolling() {
    _sdlInput.init();

    _pollTimer = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => add(GamepadPolled(_sdlInput.poll())),
    );
  }

  void _onViewModeChanged(
    ViewModeChanged event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(state.copyWith(viewMode: event.mode));
  }

  void _onMappingToggled(
    MappingToggled event,
    Emitter<MapperBlocState> emit,
  ) {
    if (!event.enabled) {
      _releaseAllHeldKeys();
    }

    emit(state.copyWith(isMappingEnabled: event.enabled));
  }

  void _onHidHideToggled(
    HidHideToggled event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(state.copyWith(isHidHideEnabled: event.enabled));
  }

  void _onQuickBindStarted(
    QuickBindStarted event,
    Emitter<MapperBlocState> emit,
  ) {
    _releaseAllHeldKeys();
    emit(
      state.copyWith(
        captureStatus: CaptureStatus.listeningKey,
        clearPendingKey: true,
      ),
    );
  }

  void _onKeyCaptured(
    KeyCaptured event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(
      state.copyWith(
        captureStatus: CaptureStatus.listeningButton,
        pendingKeyLabel: event.keyLabel.toUpperCase(),
      ),
    );
  }

  void _onBindCancelled(
    BindCancelled event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(
      state.copyWith(
        captureStatus: CaptureStatus.idle,
        clearPendingKey: true,
      ),
    );
  }

  void _onBindingDeleted(
    BindingDeleted event,
    Emitter<MapperBlocState> emit,
    ) {
      final toDelete = state.viewState.bindings
          .where((b) => b.id == event.id)
          .firstOrNull;

      if (toDelete != null) {
        _releaseKeysForButton(toDelete.sourceLabel.toLowerCase());
      }

      final updated = state.viewState.bindings.where((b) => b.id != event.id).toList();

      emit(
        state.copyWith(
          bindings: updated, 
          hasUnsavedChanges: true
        )
      );
    }

  void _onProfileSaved(
    ProfileSaved event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(state.copyWith(hasUnsavedChanges: false));
  }

  void _onGamepadPolled(
    GamepadPolled event,
    Emitter<MapperBlocState> emit,
  ) {
    final pad = event.gamepad;
    final currentButtons = pad.pressedButtons;

    final newlyPressed = currentButtons.difference(_previousPressedButtons);
    final newlyReleased = _previousPressedButtons.difference(currentButtons);

    // 1. Paso 2 de captura: AFUERA del if de isMappingEnabled / idle
    if (state.viewState.captureStatus == CaptureStatus.listeningButton &&
        newlyPressed.isNotEmpty) {
      final chosenButton = newlyPressed.first;
      final keyLabel = state.viewState.pendingKeyLabel ?? 'SPACE';

      _releaseKeysForButton(chosenButton);

      final updatedBindings = List<BindingRowItem>.from(state.viewState.bindings)
        ..removeWhere(
          (b) =>
              !b.isGamepadRemap &&
              (b.sourceLabel.toLowerCase() == chosenButton.toLowerCase() ||
                  b.targetLabel.toLowerCase() == keyLabel.toLowerCase()),
        )
        ..add(
          BindingRowItem(
            id: 'b_${chosenButton}_${DateTime.now().millisecondsSinceEpoch}',
            sourceLabel: chosenButton,
            targetLabel: keyLabel,
            isGamepadRemap: false,
          ),
        );

      _previousPressedButtons = Set<String>.from(currentButtons);

      emit(
        state.copyWith(
          bindings: updatedBindings,
          captureStatus: CaptureStatus.idle,
          clearPendingKey: true,
          hasUnsavedChanges: true,
        ),
      );
      return;
    }

    // 2. Inyección real de teclas (solo cuando Mapeo está ON y no se está capturando)
    if (state.viewState.isMappingEnabled &&
        state.viewState.captureStatus == CaptureStatus.idle) {
      for (final button in newlyPressed) {
        final keys = _resolveKeysForButton(button);
        if (keys.isNotEmpty) {
          _sendInput.sendKeysDown(keys);
          _activeHeldKeys[button] = keys;
        }
      }

      for (final button in newlyReleased) {
        final heldKeys = _activeHeldKeys.remove(button);
        if (heldKeys != null && heldKeys.isNotEmpty) {
          _sendInput.sendKeysUp(heldKeys);
        }
      }
    }

    _previousPressedButtons = Set<String>.from(currentButtons);

    // 3. Actualizar UI solo si cambió el mando o botón activo
    final firstButton =
        currentButtons.isEmpty ? null : currentButtons.first;
    final nameChanged =
        pad.deviceName != state.viewState.connectedControllerName;
    final buttonChanged =
        firstButton != state.viewState.activePressedButton;

    if (!nameChanged && !buttonChanged) return;

    emit(
      state.copyWith(
        connectedControllerName:
            pad.isConnected ? pad.deviceName : 'Sin mando',
        activePressedButton: firstButton,
        clearPressedButton: firstButton == null,
      ),
    );
  }

  /// Convierte un botón físico en una lista de teclas.
  /// Ejemplo: CTRL+C -> ['ctrl', 'c'].
  List<String> _resolveKeysForButton(String buttonCode) {
    final normalized = buttonCode.toLowerCase();

    for (final item in state.viewState.bindings) {
      if (item.isGamepadRemap) continue;

      if (item.sourceLabel.toLowerCase() == normalized) {
        return item.targetLabel
            .split('+')
            .map((k) => k.trim().toLowerCase())
            .where((k) => k.isNotEmpty)
            .toList();
      }
    }

    return const [];
  }

  /// Libera las teclas asociadas a un botón específico.
  void _releaseKeysForButton(String buttonCode) {
    final heldKeys = _activeHeldKeys.remove(buttonCode.toLowerCase());
    if (heldKeys != null && heldKeys.isNotEmpty) {
      _sendInput.sendKeysUp(heldKeys);
    }
  }

  /// Libera todas las teclas que el Bloc mantiene presionadas.
  void _releaseAllHeldKeys() {
    for (final keys in _activeHeldKeys.values) {
      if (keys.isNotEmpty) _sendInput.sendKeysUp(keys);
    }
    _activeHeldKeys.clear();
    _previousPressedButtons.clear();
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    _releaseAllHeldKeys();
    _sdlInput.dispose();

    return super.close();
  }
}
