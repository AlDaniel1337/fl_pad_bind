import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pad_bind/presentation/state/bloc/helpers/multi_tap_detector.dart';
import 'package:pad_bind/presentation/state/bloc/helpers/sequence_runner.dart';

import '../../../data/datasources/hid_hide_cli_ds.dart';
import '../../../data/datasources/local_json_profile_ds.dart';
import '../../../data/datasources/sdl2_input_ds.dart';
import '../../../data/datasources/win32_send_input_ds.dart';
import '../../../data/models/controller_profile_model.dart';
import '../../contracts/mapper_view_model.dart';
import 'helpers/input_injector_service.dart';
import 'helpers/profile_memory_store.dart';
import 'helpers/quick_switch_coordinator.dart';
import 'mapper_event.dart';
import 'mapper_state.dart';

class MapperBloc extends Bloc<MapperEvent, MapperBlocState> {
  MapperBloc({
    Sdl2InputDataSource? sdlInput,
    Win32SendInputDataSource? sendInput,
    LocalJsonProfileDataSource? profileStorage,
    HidHideCliDataSource? hidHide,
  })  : _sdlInput = sdlInput ?? Sdl2InputDataSource(),
        _hidHide = hidHide ?? HidHideCliDataSource(),
        _injector = InputInjectorService(sendInput ?? Win32SendInputDataSource()),
        _profileStore = ProfileMemoryStore(profileStorage ?? LocalJsonProfileDataSource()),
        _quickSwitch = QuickSwitchCoordinator(),
        super(
          const MapperBlocState(
            viewState: MapperViewState(
              activeProfileName: 'Shooter Genérico',
              connectedControllerName: 'Xbox Wireless Controller (Demo)',
              bindings: [
                BindingRowItem(id: 'b_jump', sourceLabel: 'south', targetLabel: 'SPACE', isGamepadRemap: false),
                BindingRowItem(id: 'b_dodge_swap', sourceLabel: 'west', targetLabel: 'Y (Norte)', isGamepadRemap: true),
              ],
            ),
          ),
        ) {
    on<ViewModeChanged>((e, emit) => emit(state.copyWith(viewMode: e.mode)));
    on<MappingToggled>(_onMappingToggled);
    on<HidHideToggled>(_onHidHideToggled);
    on<QuickBindStarted>(_onQuickBindStarted);
    on<KeyCaptured>(_onKeyCaptured);
    on<BindCancelled>((e, emit) => emit(state.copyWith(captureStatus: CaptureStatus.idle, clearPendingKey: true, clearPendingButton: true)));
    on<BindingDeleted>(_onBindingDeleted);
    on<GamepadPolled>(_onGamepadPolled);
    on<RightStickModeChanged>(_onRightStickModeChanged);
    on<MouseSensitivityChanged>((e, emit) => emit(state.copyWith(mouseSensitivity: e.sensitivity, hasUnsavedChanges: true)));
    on<PrecisionModeToggled>((e, emit) => emit(state.copyWith(isPrecisionModeEnabled: e.enabled, hasUnsavedChanges: true)));
    on<PrecisionTriggerKeyChanged>((e, emit) => emit(state.copyWith(precisionTriggerKey: e.key.trim().toLowerCase(), hasUnsavedChanges: true)));
    on<PrecisionSensitivityChanged>((e, emit) => emit(state.copyWith(precisionSensitivity: e.sensitivity, hasUnsavedChanges: true)));
    on<ProfilesLoadRequested>(_onProfilesLoadRequested);
    on<ProfileSaved>(_onProfileSaved);
    on<ProfileSelected>(_onProfileSelected);
    on<ProfileCreated>(_onProfileCreated);
    on<ProfileDuplicated>((e, emit) => add(ProfileSelected(_profileStore.duplicate(e.sourceProfile, e.newName))));
    on<ProfileDeleted>(_onProfileDeleted);
    on<ProfileRenamed>(_onProfileRenamed);
    on<ProfileImported>(_onProfileImported);
    on<ProfilesBundleExported>((e, emit) => _profileStore.exportBundle(e.profiles, e.destinationPath));
    on<QuickSwitchToggled>((e, emit) => emit(state.copyWith(isQuickSwitchEnabled: e.enabled)));
    on<QuickSwitchModifierChanged>((e, emit) => emit(state.copyWith(quickSwitchModifierKey: e.key.trim().toLowerCase())));
    on<ProfileQuickKeyChanged>(_onProfileQuickKeyChanged);
    on<ControllersRefreshRequested>(_onControllersRefreshRequested);
    on<ControllerSelected>(_onControllerSelected);
    on<ButtonBindStarted>(_onButtonBindStarted);
    on<SequencesUpdated>((e, emit) {
      _sequenceRunner.resetAll();
      emit(state.copyWith(sequences: e.sequences, hasUnsavedChanges: true));
    });

    on<BindingHoldKeyUpdated>((e, emit) {
      final cleaned = e.holdTargetLabel?.trim().toUpperCase();
      final updated = state.viewState.bindings.map((b) {
        if (b.id != e.bindingId) return b;
        return BindingRowItem(
          id: b.id,
          sourceLabel: b.sourceLabel,
          targetLabel: b.targetLabel,
          holdTargetLabel: (cleaned == null || cleaned.isEmpty) ? null : cleaned,
          isGamepadRemap: b.isGamepadRemap,
        );
      }).toList();
      emit(state.copyWith(bindings: updated, hasUnsavedChanges: true));
    });

    on<ProfileEntryTriggerChanged>(_onProfileEntryTriggerChanged);

    _startPolling();
  }

  final Sdl2InputDataSource _sdlInput;
  final HidHideCliDataSource _hidHide;
  final InputInjectorService _injector;
  final ProfileMemoryStore _profileStore;
  final QuickSwitchCoordinator _quickSwitch;

  List<ControllerProfileModel> get profiles => _profileStore.profiles;
  String get activeProfileId => _profileStore.activeProfileId;
  String? get loadedBundlePath => _profileStore.loadedBundlePath;

  final _sequenceRunner = SequenceRunner();
  final _multiTapDetector = MultiTapDetector();

  Timer? _pollTimer;
  Set<String> _previousPressedButtons = {};

  void _startPolling() {
    _sdlInput.init();
    _pollTimer = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => add(GamepadPolled(_sdlInput.poll())),
    );
  }

  void _releaseAll() {
    _injector.releaseAllHeldKeys();
    _previousPressedButtons.clear();
  }

  void _onMappingToggled(MappingToggled event, Emitter<MapperBlocState> emit) {
    if (!event.enabled) _releaseAll();
    emit(state.copyWith(isMappingEnabled: event.enabled));
  }

  Future<void> _onHidHideToggled(HidHideToggled event, Emitter<MapperBlocState> emit) async {
    if (event.enabled) {
      await _hidHide.registerCurrentAppInWhitelist();
      await _hidHide.enableCloak();
    } else {
      await _hidHide.disableCloak();
    }
    emit(state.copyWith(isHidHideEnabled: event.enabled));
  }

  void _onQuickBindStarted(QuickBindStarted event, Emitter<MapperBlocState> emit) {
    _releaseAll();
    emit(state.copyWith(captureStatus: CaptureStatus.listeningKey, clearPendingKey: true));
  }

  void _onKeyCaptured(
    KeyCaptured event,
    Emitter<MapperBlocState> emit,
  ) {
    final keyLabel = event.keyLabel.toUpperCase();

    if (state.viewState.captureStatus == CaptureStatus.listeningKeyForButton &&
        state.viewState.pendingButtonCode != null) {
      final chosenButton = state.viewState.pendingButtonCode!;
      _injector.releaseKeysForButton(chosenButton);

      final updated = List<BindingRowItem>.from(state.viewState.bindings)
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

      emit(
        state.copyWith(
          bindings: updated,
          captureStatus: CaptureStatus.idle,
          clearPendingKey: true,
          clearPendingButton: true,
          hasUnsavedChanges: true,
        ),
      );
      return;
    }

    // Flujo anterior (modo Compacto / Teclado virtual)
    emit(
      state.copyWith(
        captureStatus: CaptureStatus.listeningButton,
        pendingKeyLabel: keyLabel,
      ),
    );
  }

  void _onBindingDeleted(BindingDeleted event, Emitter<MapperBlocState> emit) {
    final toDelete = state.viewState.bindings.where((b) => b.id == event.id).firstOrNull;
    if (toDelete != null) _injector.releaseKeysForButton(toDelete.sourceLabel);
    emit(state.copyWith(bindings: state.viewState.bindings.where((b) => b.id != event.id).toList(), hasUnsavedChanges: true));
  }

  void _onGamepadPolled(GamepadPolled event, Emitter<MapperBlocState> emit) {
    // Lectura del estado actual y cálculo de transiciones
    final pad = event.gamepad;
    final isRightStickMouse = state.viewState.rightStickMode == RightStickMode.mouse;
    final currentButtons = isRightStickMouse
        ? pad.pressedButtons.where((b) => !b.startsWith('rs_')).toSet()
        : pad.pressedButtons;
    final newlyPressed = currentButtons.difference(_previousPressedButtons);
    final newlyReleased = _previousPressedButtons.difference(currentButtons);

    // Modo captura de botón (Teclado virtual / Quick Bind)
    if (state.viewState.captureStatus == CaptureStatus.listeningButton &&
        newlyPressed.isNotEmpty) {
      final chosen = newlyPressed.first;
      final keyLabel = state.viewState.pendingKeyLabel ?? 'SPACE';
      _injector.releaseKeysForButton(chosen);

      final updated = List<BindingRowItem>.from(state.viewState.bindings)
        ..removeWhere(
          (b) =>
              !b.isGamepadRemap &&
              (b.sourceLabel.toLowerCase() == chosen.toLowerCase() ||
                  b.targetLabel.toLowerCase() == keyLabel.toLowerCase()),
        )
        ..add(
          BindingRowItem(
            id: 'b_${chosen}_${DateTime.now().millisecondsSinceEpoch}',
            sourceLabel: chosen,
            targetLabel: keyLabel,
            isGamepadRemap: false,
          ),
        );

      _previousPressedButtons = Set<String>.from(currentButtons);
      emit(
        state.copyWith(
          bindings: updated,
          captureStatus: CaptureStatus.idle,
          clearPendingKey: true,
          hasUnsavedChanges: true,
        ),
      );
      return;
    }

    // Mapeo activo (solo si no estamos capturando teclas/botones)
    if (state.viewState.isMappingEnabled &&
        state.viewState.captureStatus == CaptureStatus.idle) {
      // 1. Cambio rápido de perfil (1: nada, 2: toggle, 3+: modificador + tecla)
      final switchTarget = _quickSwitch.resolveTargetProfile(
        isEnabled: state.viewState.isQuickSwitchEnabled,
        modifierKey: state.viewState.quickSwitchModifierKey,
        profiles: _profileStore.profiles,
        activeProfileId: _profileStore.activeProfileId,
        activeTargets:
            _injector.resolveTargetSet(currentButtons, state.viewState.bindings),
        newlyPressedTargets:
            _injector.resolveTargetSet(newlyPressed, state.viewState.bindings),
      );
      if (switchTarget != null) {
        _previousPressedButtons = Set<String>.from(currentButtons);
        add(ProfileSelected(switchTarget));
        return;
      }

      // 2. Secuencias cíclicas (ej. LB/RB -> 1, 2, 3, 4)
      final seqResult = _sequenceRunner.process(
        sequences: state.viewState.sequences,
        newlyPressedButtons: newlyPressed,
      );
      for (final k in seqResult.keysToTap) {
        _injector.tapKey(k);
      }

      // Excluimos los botones consumidos por secuencias para que no disparen su mapeo normal
      final filteredPressed = seqResult.consumedButtons.isEmpty
          ? newlyPressed
          : newlyPressed.difference(seqResult.consumedButtons);

      // 3. Sincronización del índice si presionaste una tecla de la secuencia (ej. cruceta -> '3')
      final pressedTargets = _injector.resolveTargetSet(
        filteredPressed,
        state.viewState.bindings,
      );
      _sequenceRunner.syncIndicesFromTargets(
        sequences: state.viewState.sequences,
        newlyPressedTargets: pressedTargets,
      );

      // 4. Inyección normal de teclas/clics hacia Windows
      _injector.processButtonTransitions(
        newlyPressed: filteredPressed,
        newlyReleased: newlyReleased,
        bindings: state.viewState.bindings,
      );

      // 5. Movimiento del mouse con el stick derecho (incluye modo precisión)
      if (isRightStickMouse) {
        _injector.processRightStickMouse(
          stickX: pad.rightStickX,
          stickY: pad.rightStickY,
          currentButtons: currentButtons,
          viewState: state.viewState,
        );
      }

      // 6. Acceso rápido por repetición continua (ej. 3 clics izquierdos -> Perfil 2)
      // Se evalúa DESPUÉS de inyectar para no agregar retraso ni bloquear acciones del juego.
      final tapSwitchTarget = _multiTapDetector.registerTapAndResolve(
        newlyPressedTargets: pressedTargets,
        profiles: _profileStore.profiles,
        activeProfileId: _profileStore.activeProfileId,
      );
      if (tapSwitchTarget != null) {
        _previousPressedButtons = Set<String>.from(currentButtons);
        add(ProfileSelected(tapSwitchTarget));
        return;
      }
    }

    //  Actualización de estado previo y UI (nombre de mando / botón activo) ─
    _previousPressedButtons = Set<String>.from(currentButtons);
    final firstButton = currentButtons.isEmpty ? null : currentButtons.first;
    if (pad.deviceName == state.viewState.connectedControllerName &&
        firstButton == state.viewState.activePressedButton) {
      return;
    }

    emit(
      state.copyWith(
        connectedControllerName:
            pad.isConnected ? pad.deviceName : 'Sin mando',
        activePressedButton: firstButton,
        clearPressedButton: firstButton == null,
      ),
    );
  }

  void _onRightStickModeChanged(RightStickModeChanged event, Emitter<MapperBlocState> emit) {
    if (event.mode == RightStickMode.mouse) {
      for (final dir in const ['rs_up', 'rs_down', 'rs_left', 'rs_right']) {
        _injector.releaseKeysForButton(dir);
      }
    }
    emit(state.copyWith(rightStickMode: event.mode, hasUnsavedChanges: true));
  }

  Future<void> _onProfilesLoadRequested(ProfilesLoadRequested event, Emitter<MapperBlocState> emit) async {
    final first = await _profileStore.loadInitial(state.viewState.bindings);
    _emitProfile(emit, first, hasUnsavedChanges: false);
  }

  Future<void> _onProfileSaved(ProfileSaved event, Emitter<MapperBlocState> emit) async {
    await _profileStore.saveActive(state.viewState);
    emit(state.copyWith(hasUnsavedChanges: false));
  }

  void _onProfileSelected(ProfileSelected event, Emitter<MapperBlocState> emit) {
    _sequenceRunner.resetAll();
    _multiTapDetector.reset();
    _injector.releaseAllHeldKeys();
    _profileStore.setActiveId(event.profile.id);
    _emitProfile(emit, event.profile, hasUnsavedChanges: false);
  }

  void _onProfileCreated(ProfileCreated event, Emitter<MapperBlocState> emit) {
    _emitProfile(emit, _profileStore.create(event.name), hasUnsavedChanges: true);
  }

  void _onProfileDeleted(ProfileDeleted event, Emitter<MapperBlocState> emit) {
    final nextActive = _profileStore.delete(event.profile.id);
    if (nextActive != null) {
      add(ProfileSelected(nextActive));
    } else {
      emit(state.copyWith(hasUnsavedChanges: true));
    }
  }

  void _onProfileRenamed(ProfileRenamed event, Emitter<MapperBlocState> emit) {
    final renamed = _profileStore.rename(event.profileId, event.newName);
    if (renamed == null) return;
    emit(renamed.id == _profileStore.activeProfileId
        ? state.copyWith(activeProfileName: renamed.name, hasUnsavedChanges: true)
        : state.copyWith(hasUnsavedChanges: true));
  }

  void _onProfileQuickKeyChanged(ProfileQuickKeyChanged event, Emitter<MapperBlocState> emit) {
    final updated = _profileStore.updateQuickKey(event.profileId, event.quickKey);
    if (updated == null) return;
    emit(updated.id == _profileStore.activeProfileId
        ? state.copyWith(activeProfileQuickKey: updated.quickSwitchKey, hasUnsavedChanges: true)
        : state.copyWith(hasUnsavedChanges: true));
  }

  Future<void> _onProfileImported(ProfileImported event, Emitter<MapperBlocState> emit) async {
    final first = await _profileStore.importBundle(event.filePath);
    if (first != null) add(ProfileSelected(first));
  }

  void _onControllersRefreshRequested(ControllersRefreshRequested event, Emitter<MapperBlocState> emit) {
    final list = _sdlInput.listControllers();
    int? activeIdx = _sdlInput.activeIndex >= 0 ? _sdlInput.activeIndex : null;
    String activeName = state.viewState.connectedControllerName ?? 'Sin mando';
    if (activeIdx == null && list.isNotEmpty && _sdlInput.selectController(list.first.index)) {
      activeIdx = list.first.index;
      activeName = list.first.name;
    }
    emit(state.copyWith(availableControllers: list.map((c) => (index: c.index, name: c.name)).toList(), selectedControllerIndex: activeIdx, connectedControllerName: activeName));
  }

  void _onControllerSelected(ControllerSelected event, Emitter<MapperBlocState> emit) {
    _releaseAll();
    if (!_sdlInput.selectController(event.index)) return;
    final selected = state.viewState.availableControllers.where((c) => c.index == event.index).firstOrNull;
    emit(state.copyWith(selectedControllerIndex: event.index, connectedControllerName: selected?.name ?? 'Mando ${event.index}', clearPressedButton: true));
  }

  void _onButtonBindStarted(
    ButtonBindStarted event,
    Emitter<MapperBlocState> emit,
  ) {
    _releaseAll();
    emit(
      state.copyWith(
        captureStatus: CaptureStatus.listeningKeyForButton,
        pendingButtonCode: event.buttonCode.toLowerCase(),
        clearPendingKey: true,
      ),
    );
  }

  void _emitProfile(Emitter<MapperBlocState> emit, ControllerProfileModel p, {required bool hasUnsavedChanges}) {
    emit(state.copyWith(
      activeProfileName: p.name,
      rightStickMode: p.rightStickMode,
      isHidHideEnabled: p.isHidHideEnabled,
      bindings: p.bindings,
      hasUnsavedChanges: hasUnsavedChanges,
      mouseSensitivity: p.mouseSensitivity,
      activeProfileQuickKey: p.quickSwitchKey,
      isPrecisionModeEnabled: p.isPrecisionModeEnabled,
      precisionTriggerKey: p.precisionTriggerKey,
      precisionSensitivity: p.precisionSensitivity,
      sequences: p.sequences,
      profiles: List<ControllerProfileModel>.unmodifiable(_profileStore.profiles),
      activeProfileId: p.id,
    ));
  }



  /// Maneja el cambio del trigger de entrada de un perfil.
  void _onProfileEntryTriggerChanged(
    ProfileEntryTriggerChanged event,
    Emitter<MapperBlocState> emit,
  ) {
    final updated = _profileStore.updateEntryTrigger(
      event.profileId,
      event.trigger,
    );
    if (updated == null) return;

    emit(
      state.copyWith(
        profiles: List<ControllerProfileModel>.unmodifiable(
          _profileStore.profiles,
        ),
        hasUnsavedChanges: true,
      ),
    );
  }

  @override
  Future<void> close() async {
    _pollTimer?.cancel();
    _releaseAll();
    await _hidHide.restoreOnExit();
    _sdlInput.dispose();
    return super.close();
  }
}