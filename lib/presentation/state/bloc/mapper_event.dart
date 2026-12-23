import '../../contracts/mapper_view_model.dart';
import '../../../domain/entities/gamepad_state.dart';

sealed class MapperEvent {
  const MapperEvent();
}

final class ViewModeChanged extends MapperEvent {
  const ViewModeChanged(this.mode);
  final AppViewMode mode;
}

final class MappingToggled extends MapperEvent {
  const MappingToggled(this.enabled);
  final bool enabled;
}

final class HidHideToggled extends MapperEvent {
  const HidHideToggled(this.enabled);
  final bool enabled;
}

final class QuickBindStarted extends MapperEvent {
  const QuickBindStarted();
}

final class BindCancelled extends MapperEvent {
  const BindCancelled();
}

final class BindingDeleted extends MapperEvent {
  const BindingDeleted(this.id);
  final String id;
}

final class ProfileSaved extends MapperEvent {
  const ProfileSaved();
}

final class GamepadPolled extends MapperEvent {
  const GamepadPolled(this.gamepad);
  final GamepadState gamepad;
}

final class KeyCaptured extends MapperEvent {
  const KeyCaptured(this.keyLabel);
  final String keyLabel;
}

final class RightStickModeChanged extends MapperEvent {
  const RightStickModeChanged(this.mode);
  final RightStickMode mode;
}