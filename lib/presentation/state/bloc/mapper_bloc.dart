import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/datasources/sdl2_input_ds.dart';
import '../../contracts/mapper_view_model.dart';
import 'mapper_event.dart';
import 'mapper_state.dart';

class MapperBloc extends Bloc<MapperEvent, MapperBlocState> {
  MapperBloc({Sdl2InputDataSource? sdlInput})
      : _sdlInput = sdlInput ?? Sdl2InputDataSource(),
        super(
          const MapperBlocState(
            viewState: MapperViewState(
              activeProfileName: 'Shooter Genérico',
              connectedControllerName: 'Xbox Wireless Controller (Demo)',
              bindings: [
                BindingRowItem(
                  id: 'b_jump',
                  sourceLabel: 'A',
                  targetLabel: 'SPACE',
                  isGamepadRemap: false,
                ),
                BindingRowItem(
                  id: 'b_w',
                  sourceLabel: 'LS↑',
                  targetLabel: 'W',
                  isGamepadRemap: false,
                ),
                BindingRowItem(
                  id: 'b_a',
                  sourceLabel: 'LS←',
                  targetLabel: 'A',
                  isGamepadRemap: false,
                ),
                BindingRowItem(
                  id: 'b_s',
                  sourceLabel: 'LS↓',
                  targetLabel: 'S',
                  isGamepadRemap: false,
                ),
                BindingRowItem(
                  id: 'b_d',
                  sourceLabel: 'LS→',
                  targetLabel: 'D',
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
    _startPolling();
  }

  final Sdl2InputDataSource _sdlInput;
  Timer? _pollTimer;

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
    emit(state.copyWith(captureStatus: CaptureStatus.listeningKey));
  }

  void _onBindCancelled(
    BindCancelled event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(state.copyWith(captureStatus: CaptureStatus.idle));
  }

  void _onBindingDeleted(
    BindingDeleted event,
    Emitter<MapperBlocState> emit,
  ) {
    final updated =
        state.viewState.bindings.where((b) => b.id != event.id).toList();

    emit(
      state.copyWith(
        bindings: updated,
        hasUnsavedChanges: true,
      ),
    );
  }

  // Save profile
  void _onProfileSaved(
    ProfileSaved event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(state.copyWith(hasUnsavedChanges: false));
  }

  // SDL2 polling
  void _startPolling() {
    _sdlInput.init();

    _pollTimer = Timer.periodic(
      const Duration(milliseconds: 30),
      (_) => add(GamepadPolled(_sdlInput.poll())),
    );
  }

  // Gamepad state
  void _onGamepadPolled(
    GamepadPolled event,
    Emitter<MapperBlocState> emit,
  ) {
    final pad = event.gamepad;

    final currentButton =
        pad.pressedButtons.isEmpty ? null : pad.pressedButtons.first;

    final nameChanged =
        pad.deviceName != state.viewState.connectedControllerName;

    final buttonChanged =
        currentButton != state.viewState.activePressedButton;

    // Evitar emisiones innecesarias
    if (!nameChanged && !buttonChanged) return;

    emit(
      state.copyWith(
        connectedControllerName:
            pad.isConnected ? pad.deviceName : 'Sin mando',
        activePressedButton: currentButton,
        clearPressedButton: currentButton == null,
      ),
    );
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    _sdlInput.dispose();

    return super.close();
  }
}