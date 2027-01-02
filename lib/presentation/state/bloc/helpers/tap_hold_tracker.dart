import 'package:flutter/foundation.dart';

class _PendingHold {
  _PendingHold({
    required this.pressedAt,
    required this.tapTarget,
    required this.holdTarget,
  });

  final DateTime pressedAt;
  final String tapTarget;
  final String holdTarget;
  bool holdActivated = false;
}

class TapHoldTracker {
  TapHoldTracker({this.thresholdMs = 250});

  final int thresholdMs;
  final Map<String, _PendingHold> _pending = {};

  /// Registra el inicio de pulsación de un botón con doble acción.
  void registerDown({
    required String button,
    required String tapTarget,
    required String holdTarget,
    DateTime? now,
  }) {
    _pending[button.toLowerCase()] = _PendingHold(
      pressedAt: now ?? DateTime.now(),
      tapTarget: tapTarget.trim().toLowerCase(),
      holdTarget: holdTarget.trim().toLowerCase(),
    );
  }

  /// Se llama en cada tick de polling (16 ms).
  /// Dispara [onHoldStart] una sola vez cuando el botón alcanza [thresholdMs].
  void tick({
    required ValueChanged<String> onHoldStart,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    for (final entry in _pending.values) {
      if (entry.holdActivated) continue;
      if (timestamp.difference(entry.pressedAt).inMilliseconds >= thresholdMs) {
        entry.holdActivated = true;
        onHoldStart(entry.holdTarget);
      }
    }
  }

  /// Se llama al soltar el botón.
  /// Devuelve true si el botón estaba siendo rastreado por TapHoldTracker.
  bool registerUp({
    required String button,
    required ValueChanged<String> onTap,
    required ValueChanged<String> onHoldEnd,
  }) {
    final entry = _pending.remove(button.toLowerCase());
    if (entry == null) return false;

    if (entry.holdActivated) {
      onHoldEnd(entry.holdTarget);
    } else {
      onTap(entry.tapTarget);
    }
    return true;
  }

  /// Libera cualquier tecla hold que hubiera quedado activa (ej. cambio de perfil o cierre).
  void releaseAll({required ValueChanged<String> onHoldEnd}) {
    for (final entry in _pending.values) {
      if (entry.holdActivated) {
        onHoldEnd(entry.holdTarget);
      }
    }
    _pending.clear();
  }
}