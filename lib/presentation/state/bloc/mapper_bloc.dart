
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uuid/uuid.dart';
import '../../../data/datasources/local_json_profile_ds.dart';
import '../../../data/models/controller_profile_model.dart';
import '../../../data/datasources/hid_hide_cli_ds.dart';

import '../../../data/datasources/sdl2_input_ds.dart';
import '../../../data/datasources/win32_send_input_ds.dart';
import '../../contracts/mapper_view_model.dart';
import 'mapper_event.dart';
import 'mapper_state.dart';

class MapperBloc extends Bloc<MapperEvent, MapperBlocState> {
  MapperBloc({
    Sdl2InputDataSource? sdlInput,
    Win32SendInputDataSource? sendInput,
    LocalJsonProfileDataSource? profileStorage,
    HidHideCliDataSource? hidHide
  })  : _sdlInput = sdlInput ?? Sdl2InputDataSource(),
        _sendInput = sendInput ?? Win32SendInputDataSource(),
        _profileStorage = profileStorage ?? LocalJsonProfileDataSource(),
        _hidHide = hidHide ?? HidHideCliDataSource(),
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
    on<RightStickModeChanged>(_onRightStickModeChanged);
    on<MouseSensitivityChanged>(_onMouseSensitivityChanged);
    on<PrecisionModeToggled>(_onPrecisionModeToggled);
    on<PrecisionTriggerKeyChanged>(_onPrecisionTriggerKeyChanged);
    on<PrecisionSensitivityChanged>(_onPrecisionSensitivityChanged);

    on<ProfileDuplicated>(_onProfileDuplicated);

    on<ProfilesLoadRequested>(_onProfilesLoadRequested);
    on<ProfileSelected>(_onProfileSelected);
    on<ProfileCreated>(_onProfileCreated);
    on<ProfileDeleted>(_onProfileDeleted);
    on<ProfileImported>(_onProfileImported);
    on<ProfilesBundleExported>(_onProfilesBundleExported);
    on<ProfileRenamed>(_onProfileRenamed);

    on<QuickSwitchToggled>(_onQuickSwitchToggled);
    on<QuickSwitchModifierChanged>(_onQuickSwitchModifierChanged);
    on<ProfileQuickKeyChanged>(_onProfileQuickKeyChanged);

    on<ControllersRefreshRequested>(_onControllersRefreshRequested);
    on<ControllerSelected>(_onControllerSelected);

    _startPolling();
  }

  final Sdl2InputDataSource _sdlInput;
  final Win32SendInputDataSource _sendInput;
  final LocalJsonProfileDataSource _profileStorage;
  final HidHideCliDataSource _hidHide;
  final Map<String, List<String>> _activeHeldKeys = {};
  static const Map<String, String> _mouseTargets = {
    'mouse_left': 'left',
    'mouse_right': 'right',
    'mouse_middle': 'middle',
  };
  
  final _uuid = const Uuid();

  List<ControllerProfileModel> _profiles = [];
  List<ControllerProfileModel> get profiles => List.unmodifiable(_profiles);
  
  String _activeProfileId = 'default';
  String get activeProfileId => _activeProfileId;
  
  String? _loadedBundlePath;
  String? get loadedBundlePath => _loadedBundlePath;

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

  Future<void> _onHidHideToggled(
    HidHideToggled event,
    Emitter<MapperBlocState> emit,
  ) async {
    if (event.enabled) {
      await _hidHide.registerCurrentAppInWhitelist();
      await _hidHide.enableCloak();
    } else {
      await _hidHide.disableCloak();
    }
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

  void _onGamepadPolled(
    GamepadPolled event,
    Emitter<MapperBlocState> emit,
  ) {
    final pad = event.gamepad;

    final isRightStickMouse = state.viewState.rightStickMode == RightStickMode.mouse;

    final currentButtons = isRightStickMouse
      ? pad.pressedButtons.where((b) => !b.startsWith('rs_')).toSet()
      : pad.pressedButtons;

    final newlyPressed = currentButtons.difference(_previousPressedButtons);
    final newlyReleased = _previousPressedButtons.difference(currentButtons);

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

    if (state.viewState.isMappingEnabled &&
        state.viewState.captureStatus == CaptureStatus.idle
    ) {

      final modKey = state.viewState.quickSwitchModifierKey.toLowerCase();
      final activeTargets = currentButtons
          .map((b) => _resolveKeysForButton(b))
          .expand((keys) => keys)
          .toSet();
      final isModifierHeld = modKey.isNotEmpty && activeTargets.contains(modKey);

      if (isModifierHeld) {
        final newlyPressedTargets = newlyPressed
            .map((b) => _resolveKeysForButton(b))
            .expand((keys) => keys)
            .toSet();
            
      for (final profile in _profiles) {
          final trigger = profile.quickSwitchKey.trim().toLowerCase();
          if (trigger.isNotEmpty &&
              trigger != modKey &&
              newlyPressedTargets.contains(trigger) &&
              profile.id != _activeProfileId) {
            add(ProfileSelected(profile));
            return; // Cambia de perfil sin inyectar la tecla
          }
        }

      }

      for (final button in newlyPressed) {
        final keys = _resolveKeysForButton(button);
        if (keys.isNotEmpty) {
          _injectDown(button, keys);
          _activeHeldKeys[button] = keys;
        }
      }

      for (final button in newlyReleased) {
        final heldKeys = _activeHeldKeys.remove(button);
        if (heldKeys != null && heldKeys.isNotEmpty) {
          _injectUp(heldKeys);
        }
      }

      if (state.viewState.isMappingEnabled &&
          state.viewState.captureStatus == CaptureStatus.idle &&
          isRightStickMouse
      ) {
        const deadzone = 0.12;

        // Verifica si el modo de precisión está habilitado y la tecla activadora se mantiene presionada
        final precisionKey = state.viewState.precisionTriggerKey.toLowerCase();
        final isHoldingPrecision = state.viewState.isPrecisionModeEnabled &&
            precisionKey.isNotEmpty &&
            currentButtons
                .expand((b) => _resolveKeysForButton(b))
                .map((k) => k.toLowerCase())
                .contains(precisionKey);

        final sensitivity = isHoldingPrecision
            ? state.viewState.precisionSensitivity
            : state.viewState.mouseSensitivity;

        double applyCurve(double axis) {
          final abs = axis.abs();
          if (abs <= deadzone) return 0.0;

          // Normaliza [deadzone..1.0] -> [0.0..1.0] y aplica curva cuadrática suave
          final normalized = (abs - deadzone) / (1.0 - deadzone);
          return (normalized * normalized) * axis.sign;
        }

        final dx = (applyCurve(pad.rightStickX) * sensitivity).round();
        final dy = (applyCurve(pad.rightStickY) * sensitivity).round();
        if (dx != 0 || dy != 0) _sendInput.sendMouseMove(dx, dy);
      }
    }

    _previousPressedButtons = Set<String>.from(currentButtons);

    final firstButton   = currentButtons.isEmpty ? null : currentButtons.first;
    final nameChanged   = pad.deviceName != state.viewState.connectedControllerName;
    final buttonChanged = firstButton != state.viewState.activePressedButton;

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

  void _injectDown(String button, List<String> targets) {
    if (targets.length == 1 && _mouseTargets.containsKey(targets.first)) {
      _sendInput.sendMouseButton(_mouseTargets[targets.first]!, isDown: true);
    } else {
      _sendInput.sendKeysDown(targets);
    }
    _activeHeldKeys[button] = targets;
  }

  void _injectUp(List<String> targets) {
    if (targets.length == 1 && _mouseTargets.containsKey(targets.first)) {
      _sendInput.sendMouseButton(_mouseTargets[targets.first]!, isDown: false);
    } else {
      _sendInput.sendKeysUp(targets);
    }
  }

  void _onRightStickModeChanged(
    RightStickModeChanged event,
    Emitter<MapperBlocState> emit,
  ) {
    // Si cambia a modo mouse, liberamos cualquier tecla que estuviera pegada en rs_*
    if (event.mode == RightStickMode.mouse) {
      for (final dir in const ['rs_up', 'rs_down', 'rs_left', 'rs_right']) {
        _releaseKeysForButton(dir);
      }
    }

    emit(
      state.copyWith(
        rightStickMode: event.mode,
        hasUnsavedChanges: true,
      ),
    );
  }

  Future<void> _onProfilesLoadRequested(
    ProfilesLoadRequested event,
    Emitter<MapperBlocState> emit,
  ) async {
    _profiles = await _profileStorage.loadAll();
    if (_profiles.isEmpty) {
      final starter = ControllerProfileModel(
        id: _uuid.v4(),
        name: 'Perfil Base',
        bindings: state.viewState.bindings,
      );
      await _profileStorage.save(starter);
      _profiles = [starter];
    }

    final first = _profiles.first;
    _activeProfileId = first.id;
    emit(
      state.copyWith(
        activeProfileName: first.name,
        rightStickMode: first.rightStickMode,
        isHidHideEnabled: first.isHidHideEnabled,
        bindings: first.bindings,
        hasUnsavedChanges: false,
        mouseSensitivity: first.mouseSensitivity,
      ),
    );
  }

  Future<void> _onProfileSaved(
    ProfileSaved event,
    Emitter<MapperBlocState> emit,
  ) async {

    final updatedModel = ControllerProfileModel(
      id: _activeProfileId,
      name: state.viewState.activeProfileName,
      rightStickMode: state.viewState.rightStickMode,
      mouseSensitivity: state.viewState.mouseSensitivity,
      isHidHideEnabled: state.viewState.isHidHideEnabled,
      quickSwitchKey: state.viewState.activeProfileQuickKey,
      bindings: state.viewState.bindings,
      isPrecisionModeEnabled: state.viewState.isPrecisionModeEnabled,
      precisionTriggerKey: state.viewState.precisionTriggerKey,
      precisionSensitivity: state.viewState.precisionSensitivity,
    );

    // Actualizar en memoria
    final idx = _profiles.indexWhere((p) => p.id == _activeProfileId);
    if (idx >= 0) {
      _profiles[idx] = updatedModel;
    } else {
      _profiles.add(updatedModel);
    }

    // Si hay un archivo JSON cargado, actualizar/agregar SOLO este perfil ahí
    if (_loadedBundlePath != null) {
      await _profileStorage.upsertProfileInBundle(
        _loadedBundlePath!,
        updatedModel,
      );
    }

    emit(state.copyWith(hasUnsavedChanges: false));
  }

  void _onProfileSelected(
    ProfileSelected event,
    Emitter<MapperBlocState> emit,
  ) {
    _releaseAllHeldKeys();
    _activeProfileId = event.profile.id;
    emit(
      state.copyWith(
        activeProfileName: event.profile.name,
        rightStickMode: event.profile.rightStickMode,
        isHidHideEnabled: event.profile.isHidHideEnabled,
        bindings: event.profile.bindings,
        hasUnsavedChanges: false,
        mouseSensitivity: event.profile.mouseSensitivity,
        activeProfileQuickKey: event.profile.quickSwitchKey,
        isPrecisionModeEnabled: event.profile.isPrecisionModeEnabled,
        precisionTriggerKey: event.profile.precisionTriggerKey,
        precisionSensitivity: event.profile.precisionSensitivity,
      ),
    );
  }

  void _onProfileCreated(
    ProfileCreated event,
    Emitter<MapperBlocState> emit,
  ) {
    final created = ControllerProfileModel(
      id: _uuid.v4(),
      name: event.name,
      bindings: const [],
    );

    // Solo se agrega en memoria; se guardará en el JSON cuando el usuario presione Guardar o Exportar.
    _profiles = [..._profiles, created];
    _activeProfileId = created.id;

    emit(
      state.copyWith(
        activeProfileName: created.name,
        activeProfileQuickKey: '',
        bindings: const [],
        hasUnsavedChanges: true,
      ),
    );
  }

  void _onProfileDeleted(
    ProfileDeleted event,
    Emitter<MapperBlocState> emit,
  ) {
    _profiles = _profiles.where((p) => p.id != event.profile.id).toList();

    if (_profiles.isEmpty) {
      // Crear un perfil vacío temporal en memoria si se borró el último
      final fallback = ControllerProfileModel(
        id: _uuid.v4(),
        name: 'Perfil Nuevo',
        bindings: const [],
      );
      _profiles = [fallback];
      add(ProfileSelected(fallback));
      return;
    }

    if (event.profile.id == _activeProfileId) {
      add(ProfileSelected(_profiles.first));
    } else {
      emit(state.copyWith(hasUnsavedChanges: true));
    }
  }

  /// Importa un archivo JSON como paquete:
  /// - Reemplaza la lista en memoria (_profiles).
  /// - Guarda _loadedBundlePath para que "Guardar" actualice solo el perfil activo en ese archivo.
  /// - NO modifica ni copia el archivo JSON original.
  Future<void> _onProfileImported(
    ProfileImported event,
    Emitter<MapperBlocState> emit,
  ) async {
    final loaded = await _profileStorage.loadBundleFromFile(event.filePath);
    if (loaded.isEmpty) return;

    _loadedBundlePath = event.filePath;
    _profiles = loaded;
    add(ProfileSelected(_profiles.first));
  }

  /// Exporta únicamente los perfiles seleccionados hacia un nuevo archivo JSON.
  Future<void> _onProfilesBundleExported(
    ProfilesBundleExported event,
    Emitter<MapperBlocState> emit,
  ) async {
    if (event.profiles.isEmpty) return;
    await _profileStorage.saveBundleToFile(
      event.destinationPath,
      event.profiles,
    );
  }

  void _onMouseSensitivityChanged(
    MouseSensitivityChanged event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(
      state.copyWith(
        mouseSensitivity: event.sensitivity,
        hasUnsavedChanges: true,
      ),
    );
  }

  void _onProfileDuplicated(
    ProfileDuplicated event,
    Emitter<MapperBlocState> emit,
  ) {
    final copy = ControllerProfileModel(
      id: _uuid.v4(),
      name: event.newName,
      rightStickMode: event.sourceProfile.rightStickMode,
      mouseSensitivity: event.sourceProfile.mouseSensitivity,
      isHidHideEnabled: event.sourceProfile.isHidHideEnabled,
      quickSwitchKey: '', // Evita duplicar la tecla de cambio rápido
      bindings: List<BindingRowItem>.from(event.sourceProfile.bindings),
      isPrecisionModeEnabled: event.sourceProfile.isPrecisionModeEnabled,
      precisionTriggerKey: event.sourceProfile.precisionTriggerKey,
      precisionSensitivity: event.sourceProfile.precisionSensitivity,
    );

    _profiles = [..._profiles, copy];
    add(ProfileSelected(copy));
  }

  void _onQuickSwitchToggled(
    QuickSwitchToggled event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(state.copyWith(isQuickSwitchEnabled: event.enabled));
  }

  void _onQuickSwitchModifierChanged(
    QuickSwitchModifierChanged event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(
      state.copyWith(
        quickSwitchModifierKey: event.key.trim().toLowerCase(),
      ),
    );
  }

  void _onProfileQuickKeyChanged(
    ProfileQuickKeyChanged event,
    Emitter<MapperBlocState> emit,
  ) {
    final normalized = event.quickKey.trim().toLowerCase();
    final idx = _profiles.indexWhere((p) => p.id == event.profileId);
    if (idx == -1) return;

    final current = _profiles[idx];
    final updated = ControllerProfileModel(
      id: current.id,
      name: current.name,
      rightStickMode: current.rightStickMode,
      mouseSensitivity: current.mouseSensitivity,
      isHidHideEnabled: current.isHidHideEnabled,
      quickSwitchKey: normalized,
      bindings: current.bindings,
      isPrecisionModeEnabled: current.isPrecisionModeEnabled,
      precisionTriggerKey: current.precisionTriggerKey,
      precisionSensitivity: current.precisionSensitivity,
    );

    _profiles[idx] = updated;

    if (updated.id == _activeProfileId) {
      emit(
        state.copyWith(
          activeProfileQuickKey: normalized,
          hasUnsavedChanges: true,
        ),
      );
    } else {
      emit(state.copyWith(hasUnsavedChanges: true));
    }
  }

  void _onControllersRefreshRequested(
    ControllersRefreshRequested event,
    Emitter<MapperBlocState> emit,
  ) {
    final list = _sdlInput.listControllers();
    final mapped = list.map((c) => (index: c.index, name: c.name)).toList();

    // Si aún no hay mando seleccionado y hay al menos uno, abrir el primero
    int? activeIdx = _sdlInput.activeIndex >= 0 ? _sdlInput.activeIndex : null;
    String activeName = state.viewState.connectedControllerName ?? 'Sin mando';

    if (activeIdx == null && list.isNotEmpty) {
      if (_sdlInput.selectController(list.first.index)) {
        activeIdx = list.first.index;
        activeName = list.first.name;
      }
    }

    emit(
      state.copyWith(
        availableControllers: mapped,
        selectedControllerIndex: activeIdx,
        connectedControllerName: activeName,
      ),
    );
  }

  void _onControllerSelected(
    ControllerSelected event,
    Emitter<MapperBlocState> emit,
  ) {
    _releaseAllHeldKeys();
    final ok = _sdlInput.selectController(event.index);
    if (!ok) return;

    final selected = state.viewState.availableControllers
        .where((c) => c.index == event.index)
        .firstOrNull;

    emit(
      state.copyWith(
        selectedControllerIndex: event.index,
        connectedControllerName: selected?.name ?? 'Mando ${event.index}',
        clearPressedButton: true,
      ),
    );
  }

  void _onProfileRenamed(
    ProfileRenamed event,
    Emitter<MapperBlocState> emit,
  ) {
    final trimmed = event.newName.trim();
    if (trimmed.isEmpty) return;

    final idx = _profiles.indexWhere((p) => p.id == event.profileId);
    if (idx == -1) return;

    final current = _profiles[idx];
    final renamed = ControllerProfileModel(
      id: current.id,
      name: trimmed,
      schemaVersion: current.schemaVersion,
      rightStickMode: current.rightStickMode,
      mouseSensitivity: current.mouseSensitivity,
      isHidHideEnabled: current.isHidHideEnabled,
      quickSwitchKey: current.quickSwitchKey,
      bindings: current.bindings,
      isPrecisionModeEnabled: current.isPrecisionModeEnabled,
      precisionTriggerKey: current.precisionTriggerKey,
      precisionSensitivity: current.precisionSensitivity,
    );

    _profiles[idx] = renamed;

    // Si es el perfil activo, actualizamos el nombre en pantalla al instante
    if (renamed.id == _activeProfileId) {
      emit(
        state.copyWith(
          activeProfileName: trimmed,
          hasUnsavedChanges: true,
        ),
      );
    } else {
      emit(state.copyWith(hasUnsavedChanges: true));
    }
  }

  void _onPrecisionModeToggled(
    PrecisionModeToggled event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(
      state.copyWith(
        isPrecisionModeEnabled: event.enabled,
        hasUnsavedChanges: true,
      ),
    );
  }

  void _onPrecisionTriggerKeyChanged(
    PrecisionTriggerKeyChanged event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(
      state.copyWith(
        precisionTriggerKey: event.key.trim().toLowerCase(),
        hasUnsavedChanges: true,
      ),
    );
  }

  void _onPrecisionSensitivityChanged(
    PrecisionSensitivityChanged event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(
      state.copyWith(
        precisionSensitivity: event.sensitivity,
        hasUnsavedChanges: true,
      ),
    );
  }

  @override
  Future<void> close() async {
    _pollTimer?.cancel();
    _releaseAllHeldKeys();
    await _hidHide.restoreOnExit();
    _sdlInput.dispose();
    return super.close();
  }
}
