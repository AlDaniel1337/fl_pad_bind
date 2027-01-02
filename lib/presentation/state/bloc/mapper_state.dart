import 'package:equatable/equatable.dart';
import 'package:pad_bind/data/models/button_sequence_model.dart';
import 'package:pad_bind/data/models/controller_profile_model.dart';
import '../../contracts/mapper_view_model.dart';

/// Estado interno de BLoC. Se traduce a MapperViewState en el adaptador.
class MapperBlocState extends Equatable {
  const MapperBlocState({
    required this.viewState,
  });

  final MapperViewState viewState;

  MapperBlocState copyWith({
    AppViewMode? viewMode,
    String? activeProfileName,
    String? connectedControllerName,
    bool? isMappingEnabled,
    bool? isHidHideEnabled,
    bool? hasUnsavedChanges,
    CaptureStatus? captureStatus,
    List<BindingRowItem>? bindings,
    String? activePressedButton,
    bool clearPressedButton = false,
    bool clearPendingKey = false,
    String? pendingKeyLabel,
    RightStickMode? rightStickMode, 
    double? mouseSensitivity,
    String? activeProfileQuickKey,
    bool? isQuickSwitchEnabled,
    String? quickSwitchModifierKey,
    List<({int index, String name})>? availableControllers,
    int? selectedControllerIndex,
    bool? isPrecisionModeEnabled,
    String? precisionTriggerKey,
    double? precisionSensitivity,
    String? pendingButtonCode,
    bool clearPendingButton = false,
    List<ButtonSequenceModel>? sequences,
    List<ControllerProfileModel>? profiles,
    String? activeProfileId,
  }) {
    return MapperBlocState(
      viewState: MapperViewState(
        viewMode: viewMode ?? viewState.viewMode,
        activeProfileName: activeProfileName ?? viewState.activeProfileName,
        connectedControllerName: connectedControllerName ?? viewState.connectedControllerName,
        isMappingEnabled: isMappingEnabled ?? viewState.isMappingEnabled,
        isHidHideEnabled: isHidHideEnabled ?? viewState.isHidHideEnabled,
        hasUnsavedChanges: hasUnsavedChanges ?? viewState.hasUnsavedChanges,
        captureStatus: captureStatus ?? viewState.captureStatus,
        bindings: bindings ?? viewState.bindings,
        activePressedButton: clearPressedButton ? null : (activePressedButton ?? viewState.activePressedButton),
        pendingKeyLabel: clearPendingKey ? null : (pendingKeyLabel ?? viewState.pendingKeyLabel),
        rightStickMode: rightStickMode ?? viewState.rightStickMode,
        mouseSensitivity: mouseSensitivity ?? viewState.mouseSensitivity,
        activeProfileQuickKey: activeProfileQuickKey ?? viewState.activeProfileQuickKey,
        isQuickSwitchEnabled: isQuickSwitchEnabled ?? viewState.isQuickSwitchEnabled,
        quickSwitchModifierKey: quickSwitchModifierKey ?? viewState.quickSwitchModifierKey,
        availableControllers: availableControllers ?? viewState.availableControllers,
        selectedControllerIndex: selectedControllerIndex ?? viewState.selectedControllerIndex,
        isPrecisionModeEnabled: isPrecisionModeEnabled ?? viewState.isPrecisionModeEnabled,
        precisionTriggerKey: precisionTriggerKey ?? viewState.precisionTriggerKey,
        precisionSensitivity: precisionSensitivity ?? viewState.precisionSensitivity,
        pendingButtonCode: pendingButtonCode ?? viewState.pendingButtonCode,
        sequences: sequences ?? viewState.sequences,
        profiles: profiles ?? viewState.profiles,
        activeProfileId: activeProfileId ?? viewState.activeProfileId,
      ),
    );
  }

  @override
  List<Object?> get props => [
        viewState.viewMode,
        viewState.activeProfileName,
        viewState.connectedControllerName,
        viewState.isMappingEnabled,
        viewState.isHidHideEnabled,
        viewState.hasUnsavedChanges,
        viewState.captureStatus,
        viewState.bindings,
        viewState.activePressedButton,
        viewState.pendingKeyLabel,
        viewState.rightStickMode,
        viewState.mouseSensitivity,
        viewState.activeProfileQuickKey,
        viewState.isQuickSwitchEnabled,
        viewState.quickSwitchModifierKey,
        viewState.availableControllers,
        viewState.selectedControllerIndex,
        viewState.isPrecisionModeEnabled,
        viewState.precisionTriggerKey,
        viewState.precisionSensitivity,
        viewState.pendingButtonCode,
        viewState.sequences,
        viewState.profiles,
        viewState.activeProfileId,
      ];
}