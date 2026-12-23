import 'package:flutter/foundation.dart';

///: Modos visuales principales de PadBind.
enum AppViewMode {
  compact,
  extended,
  gamepad,
}



///: Estado del flujo de captura en vivo.
enum CaptureStatus {
  idle,
  listeningKey,
  listeningButton,
}



///: Modelo ligero para renderizar una fila de mapeo en la UI sin depender del dominio.
class BindingRowItem {
  const BindingRowItem({
    required this.id,
    required this.sourceLabel,
    required this.targetLabel,
    required this.isGamepadRemap,
  });

  final String id;
  final String sourceLabel;
  final String targetLabel;
  final bool isGamepadRemap;
}



///: Snapshot inmutable de lo que la UI necesita pintar.
class MapperViewState {
  const MapperViewState({
    this.viewMode = AppViewMode.compact,
    this.activeProfileName = 'Sin perfil',
    this.connectedControllerName,
    this.activePressedButton,
    this.isMappingEnabled = false,
    this.isHidHideEnabled = false,
    this.hasUnsavedChanges = false,
    this.captureStatus = CaptureStatus.idle,
    this.bindings = const [],
  });

  final AppViewMode viewMode;
  final String activeProfileName;
  final String? connectedControllerName;
  final String? activePressedButton;
  final bool isMappingEnabled;
  final bool isHidHideEnabled;
  final bool hasUnsavedChanges;
  final CaptureStatus captureStatus;
  final List<BindingRowItem> bindings;

  bool get isControllerConnected => connectedControllerName != null;
}

///: Callbacks puros para desacoplar las vistas de BLoC / GetX.
class MapperViewCallbacks {
  const MapperViewCallbacks({
    required this.onChangeViewMode,
    required this.onToggleMapping,
    required this.onToggleHidHide,
    required this.onOpenProfiles,
    required this.onSaveProfile,
    required this.onStartQuickBind,
    required this.onCancelBind,
    required this.onEditBinding,
    required this.onDeleteBinding,
  });

  final ValueChanged<AppViewMode> onChangeViewMode;
  final ValueChanged<bool> onToggleMapping;
  final ValueChanged<bool> onToggleHidHide;
  final VoidCallback onOpenProfiles;
  final VoidCallback onSaveProfile;
  final VoidCallback onStartQuickBind;
  final VoidCallback onCancelBind;
  final ValueChanged<String> onEditBinding;
  final ValueChanged<String> onDeleteBinding;
}