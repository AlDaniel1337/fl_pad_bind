import '../../../../data/models/controller_profile_model.dart';

class QuickSwitchCoordinator {
  QuickSwitchCoordinator();

  /// Evita volver a disparar el cambio hasta que el usuario suelte la tecla modificadora.
  bool _waitingForRelease = false;

  ControllerProfileModel? resolveTargetProfile({
    required bool isEnabled,
    required String modifierKey,
    required List<ControllerProfileModel> profiles,
    required String activeProfileId,
    required Set<String> activeTargets,
    required Set<String> newlyPressedTargets,
  }) {
    if (!isEnabled) {
      _waitingForRelease = false;
      return null;
    }

    final modKey = modifierKey.trim().toLowerCase();
    if (modKey.isEmpty || profiles.length <= 1) {
      _waitingForRelease = false;
      return null;
    }

    final isModifierHeld = activeTargets.contains(modKey);

    // Si el usuario ya soltó la tecla modificadora, desbloqueamos para el próximo cambio
    if (!isModifierHeld) {
      _waitingForRelease = false;
      return null;
    }

    // 2 perfiles: alternar UNA sola vez por pulsación
    if (profiles.length == 2) {
      if (_waitingForRelease || !newlyPressedTargets.contains(modKey)) {
        return null;
      }
      _waitingForRelease = true;
      return profiles.firstWhere((p) => p.id != activeProfileId);
    }

    // 3+ perfiles: sostener modificador + presionar la tecla asignada al perfil
    for (final profile in profiles) {
      final trigger = profile.quickSwitchKey.trim().toLowerCase();
      if (trigger.isNotEmpty &&
          trigger != modKey &&
          newlyPressedTargets.contains(trigger) &&
          profile.id != activeProfileId) {
        return profile;
      }
    }
    return null;
  }
}