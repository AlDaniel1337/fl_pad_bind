import 'package:flutter_bloc/flutter_bloc.dart';
import '../../contracts/mapper_view_model.dart';
import 'mapper_event.dart';
import 'mapper_state.dart';

class MapperBloc extends Bloc<MapperEvent, MapperBlocState> {
  MapperBloc()
      : super(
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
    emit(state.copyWith(bindings: updated, hasUnsavedChanges: true));
  }

  void _onProfileSaved(
    ProfileSaved event,
    Emitter<MapperBlocState> emit,
  ) {
    emit(state.copyWith(hasUnsavedChanges: false));
  }
}