import 'package:pad_bind/data/models/button_sequence_model.dart';
import 'package:pad_bind/data/models/controller_profile_model.dart';
import 'package:pad_bind/data/models/entry_trigger_model.dart';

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

final class ProfilesLoadRequested extends MapperEvent {
  const ProfilesLoadRequested();
}

final class ProfileSelected extends MapperEvent {
  const ProfileSelected(this.profile);
  final ControllerProfileModel profile;
}

final class ProfileCreated extends MapperEvent {
  const ProfileCreated(this.name);
  final String name;
}

final class ProfileDeleted extends MapperEvent {
  const ProfileDeleted(this.profile);
  final ControllerProfileModel profile;
}

final class ProfileImported extends MapperEvent {
  const ProfileImported(this.filePath);
  final String filePath;
}

final class ProfilesBundleExported extends MapperEvent {
  const ProfilesBundleExported(this.profiles, this.destinationPath);
  final List<ControllerProfileModel> profiles;
  final String destinationPath;
}

final class MouseSensitivityChanged extends MapperEvent {
  const MouseSensitivityChanged(this.sensitivity);
  final double sensitivity;
}

final class ProfileDuplicated extends MapperEvent {
  const ProfileDuplicated(this.sourceProfile, this.newName);
  final ControllerProfileModel sourceProfile;
  final String newName;
}

final class QuickSwitchToggled extends MapperEvent {
  const QuickSwitchToggled(this.enabled);
  final bool enabled;
}

final class QuickSwitchModifierChanged extends MapperEvent {
  const QuickSwitchModifierChanged(this.key);
  final String key;
}

final class ProfileQuickKeyChanged extends MapperEvent {
  const ProfileQuickKeyChanged(this.profileId, this.quickKey);
  final String profileId;
  final String quickKey;
}

final class ControllersRefreshRequested extends MapperEvent {
  const ControllersRefreshRequested();
}

final class ControllerSelected extends MapperEvent {
  const ControllerSelected(this.index);
  final int index;
}

final class ProfileRenamed extends MapperEvent {
  const ProfileRenamed(this.profileId, this.newName);
  final String profileId;
  final String newName;
}

final class PrecisionModeToggled extends MapperEvent {
  const PrecisionModeToggled(this.enabled);
  final bool enabled;
}

final class PrecisionTriggerKeyChanged extends MapperEvent {
  const PrecisionTriggerKeyChanged(this.key);
  final String key;
}

final class PrecisionSensitivityChanged extends MapperEvent {
  const PrecisionSensitivityChanged(this.sensitivity);
  final double sensitivity;
}

final class ButtonBindStarted extends MapperEvent {
  const ButtonBindStarted(this.buttonCode);
  final String buttonCode;
}

final class SequencesUpdated extends MapperEvent {
  const SequencesUpdated(this.sequences);
  final List<ButtonSequenceModel> sequences;
}

final class ProfileEntryTriggerChanged extends MapperEvent {
  const ProfileEntryTriggerChanged({
    required this.profileId,
    this.trigger,
  });

  final String profileId;
  final EntryTriggerModel? trigger;
}

final class BindingHoldKeyUpdated extends MapperEvent {
  const BindingHoldKeyUpdated({
    required this.bindingId,
    required this.holdTargetLabel,
  });

  final String bindingId;
  final String? holdTargetLabel;
}