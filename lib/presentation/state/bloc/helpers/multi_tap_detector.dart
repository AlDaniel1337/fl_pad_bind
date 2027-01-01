import '../../../../data/models/controller_profile_model.dart';

class MultiTapDetector {
  String? _lastTarget;
  int _consecutiveCount = 0;
  DateTime? _lastTapTime;

  void reset() {
    _lastTarget = null;
    _consecutiveCount = 0;
    _lastTapTime = null;
  }

  /// Registra el target recién presionado (ej. 'mouse_left') y devuelve
  /// el perfil destino si se cumplió su regla de repetición continua.
  ControllerProfileModel? registerTapAndResolve({
    required Set<String> newlyPressedTargets,
    required List<ControllerProfileModel> profiles,
    required String activeProfileId,
    DateTime? now,
  }) {
    if (newlyPressedTargets.isEmpty) return null;

    // Si se presionaron 2+ targets distintos a la vez, se rompe la continuidad
    if (newlyPressedTargets.length > 1) {
      reset();
      return null;
    }

    final target = newlyPressedTargets.first.trim().toLowerCase();
    final timestamp = now ?? DateTime.now();

    if (_lastTarget == target && _lastTapTime != null) {
      _consecutiveCount += 1;
    } else {
      _lastTarget = target;
      _consecutiveCount = 1;
    }

    final previousTime = _lastTapTime;
    _lastTapTime = timestamp;

    for (final profile in profiles) {
      if (profile.id == activeProfileId) continue; // Ignora si ya estás en ese perfil
      final rule = profile.entryTrigger;
      if (rule == null || !rule.isEnabled) continue;

      if (rule.targetKey.trim().toLowerCase() != target) continue;
      if (_consecutiveCount < rule.requiredCount) continue;

      // Verifica si ocurrió dentro del margen de tiempo desde el toque anterior
      if (previousTime != null &&
          timestamp.difference(previousTime).inMilliseconds <= rule.windowMs) {
        reset();
        return profile;
      }
    }

    return null;
  }
}