import 'package:flutter/foundation.dart';
import 'package:pad_bind/data/models/button_sequence_model.dart';
import 'package:pad_bind/data/models/controller_profile_model.dart';
import 'package:pad_bind/data/models/entry_trigger_model.dart';

///: Modos visuales principales de PadBind.
enum AppViewMode {
  compact,
  extended,
  visualController,
}



///: Estado del flujo de captura en vivo.
enum CaptureStatus {
  idle,
  listeningKey,
  listeningButton,
  listeningKeyForButton
}



///: Comportamiento de la palanca derecha.
enum RightStickMode {
  mouse,    // Movimiento automático del cursor (ideal para juegos 3D / cámara)
  mappable, // Se comporta como 4 direcciones mapeables (rs_up, rs_down, rs_left, rs_right)
}



///: Modelo ligero para renderizar una fila de mapeo en la UI sin depender del dominio.
class BindingRowItem {
  const BindingRowItem({
    required this.id,
    required this.sourceLabel,
    required this.targetLabel,
    required this.isGamepadRemap,
    this.holdTargetLabel,
  });

  final String id;
  final String sourceLabel;
  final String targetLabel;
  final bool isGamepadRemap;
  final String? holdTargetLabel;

  bool get hasHoldAction => holdTargetLabel != null && holdTargetLabel!.trim().isNotEmpty;
}



///: Snapshot inmutable de lo que la UI necesita pintar.
class MapperViewState {

  final AppViewMode viewMode;
  final String activeProfileName;
  final String? connectedControllerName;
  final String? activePressedButton;
  final String? pendingKeyLabel;
  final bool isMappingEnabled;
  final bool isHidHideEnabled;
  final bool hasUnsavedChanges;
  final CaptureStatus captureStatus;
  final List<BindingRowItem> bindings;
  final RightStickMode rightStickMode;
  final double mouseSensitivity;
  final bool isPrecisionModeEnabled;
  final String precisionTriggerKey;
  final double precisionSensitivity;
  final String activeProfileQuickKey;
  final bool isQuickSwitchEnabled;
  final String quickSwitchModifierKey;
  final List<({int index, String name})> availableControllers;
  final int? selectedControllerIndex;
  final String? pendingButtonCode;
  final List<ButtonSequenceModel> sequences;
  final List<ControllerProfileModel> profiles;
  final String activeProfileId;

  const MapperViewState({
    this.viewMode = AppViewMode.compact,
    this.activeProfileName = 'Sin perfil',
    this.connectedControllerName,
    this.activePressedButton,
    this.pendingKeyLabel,
    this.isMappingEnabled = false,
    this.isHidHideEnabled = false,
    this.hasUnsavedChanges = false,
    this.captureStatus = CaptureStatus.idle,
    this.bindings = const [],
    this.rightStickMode = RightStickMode.mouse,
    this.mouseSensitivity = 42.0,
    this.isPrecisionModeEnabled = false,
    this.precisionTriggerKey = 'alt',
    this.precisionSensitivity = 5.0,
    this.activeProfileQuickKey = '',
    this.isQuickSwitchEnabled = false,
    this.quickSwitchModifierKey = '0',
    this.availableControllers = const [],
    this.selectedControllerIndex,
    this.pendingButtonCode,
    this.sequences = const [],
    this.profiles = const [], 
    this.activeProfileId = ''
  });


  bool get isControllerConnected => connectedControllerName != null;
}

///: Callbacks puros para desacoplar las vistas de BLoC / GetX.
class MapperViewCallbacks {

  final ValueChanged<AppViewMode> onChangeViewMode;
  final ValueChanged<bool> onToggleMapping;
  final ValueChanged<bool> onToggleHidHide;
  final ValueChanged<bool> onTogglePrecisionMode;
  final ValueChanged<String> onChangePrecisionTriggerKey;
  final ValueChanged<double> onChangePrecisionSensitivity;
  final VoidCallback onOpenProfiles;
  final VoidCallback onSaveProfile;
  final VoidCallback onStartQuickBind;
  final ValueChanged<String> onKeyCaptured;
  final VoidCallback onCancelBind;
  final ValueChanged<String> onEditBinding;
  final ValueChanged<String> onDeleteBinding;
  final ValueChanged<RightStickMode> onChangeRightStickMode;
  final ValueChanged<double> onChangeMouseSensitivity;
  final ValueChanged<bool> onToggleQuickSwitch;
  final ValueChanged<String> onChangeQuickSwitchModifier;
  final ValueChanged<String> onChangeProfileQuickKey;
  final VoidCallback onRefreshControllers;
  final ValueChanged<int> onSelectController;
  final ValueChanged<String> onStartButtonBind;
  final ValueChanged<List<ButtonSequenceModel>> onSequencesChanged;
  final void Function(String profileId, EntryTriggerModel? trigger) onEntryTriggerChanged;

  const MapperViewCallbacks({
    required this.onChangeViewMode,
    required this.onToggleMapping,
    required this.onToggleHidHide,
    required this.onOpenProfiles,
    required this.onSaveProfile,
    required this.onStartQuickBind,
    required this.onKeyCaptured,
    required this.onCancelBind,
    required this.onEditBinding,
    required this.onDeleteBinding,
    required this.onChangeRightStickMode,
    required this.onChangeMouseSensitivity,
    required this.onToggleQuickSwitch,
    required this.onChangeQuickSwitchModifier,
    required this.onChangeProfileQuickKey,
    required this.onRefreshControllers,
    required this.onSelectController,
    required this.onTogglePrecisionMode,
    required this.onChangePrecisionTriggerKey,
    required this.onChangePrecisionSensitivity,
    required this.onStartButtonBind,
    required this.onSequencesChanged,
    required this.onEntryTriggerChanged,
  });

}