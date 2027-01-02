import 'package:pad_bind/presentation/state/bloc/helpers/tap_hold_tracker.dart';

import '../../../../data/datasources/win32_send_input_ds.dart';
import '../../../contracts/mapper_view_model.dart';

class InputInjectorService {
  InputInjectorService(this._sendInput);

  final Win32SendInputDataSource _sendInput;
  final Map<String, List<String>> _activeHeldKeys = {};
  final _tapHold = TapHoldTracker(thresholdMs: 250);

  static const Map<String, String> _mouseTargets = {
    'mouse_left': 'left',
    'mouse_right': 'right',
    'mouse_middle': 'middle',
  };



  /// Convierte un botón físico en una lista de teclas (ej: CTRL+C -> ['ctrl', 'c']).
  List<String> resolveKeysForButton(
    String buttonCode,
    List<BindingRowItem> bindings,
  ) {
    final normalized = buttonCode.toLowerCase();
    for (final item in bindings) {
      if (item.isGamepadRemap) continue;
      if (item.sourceLabel.toLowerCase() == normalized) {
        return item.targetLabel
          .split('+')
          .map((k) => k.trim().toLowerCase())
          .where((k) => k.isNotEmpty)
          .toList();
      }
    }
    return const [];
  }



  /// Resuelve un conjunto de teclas objetivo a partir de una lista de botones físicos.
  Set<String> resolveTargetSet(
    Iterable<String> buttons,
    List<BindingRowItem> bindings,
  ) {
    return buttons
      .expand((b) => resolveKeysForButton(b, bindings))
      .map((k) => k.toLowerCase())
      .toSet();
  }



  /// Procesa las transiciones de botones, inyectando las teclas correspondientes.
  void processButtonTransitions({
    required Set<String> newlyPressed,
    required Set<String> newlyReleased,
    required List<BindingRowItem> bindings,
  }) {

    for (final button in newlyPressed) {
      final binding = _findBinding(button, bindings);
      if (binding == null) continue;

      if (binding.hasHoldAction) {
        // Inicia tracking de 250 ms sin inyectar todavía
        _tapHold.registerDown(
          button: button,
          tapTarget: binding.targetLabel,
          holdTarget: binding.holdTargetLabel!,
        );
      } else {
        final keys = resolveKeysForButton(button, bindings);
        if (keys.isNotEmpty) _injectDown(button, keys);
      }
    }

    // Evalúa si algún botón sostenido ya cumplió los 250 ms
    _tapHold.tick(
      onHoldStart: (holdTarget) => _injectDown(holdTarget, [holdTarget]),
    );

    for (final button in newlyReleased) {
      final handledByTapHold = _tapHold.registerUp(
        button: button,
        onTap: (tapTarget) => tapKey(tapTarget),
        onHoldEnd: (holdTarget) => _injectUp([holdTarget]),
      );
      if (handledByTapHold) continue;

      final heldKeys = _activeHeldKeys.remove(button);
      if (heldKeys != null && heldKeys.isNotEmpty) {
        _injectUp(heldKeys);
      }
    }
  }



  /// Busca el binding correspondiente a un botón físico específico.
  BindingRowItem? _findBinding(String buttonCode, List<BindingRowItem> bindings) {
    final normalized = buttonCode.toLowerCase();
    for (final item in bindings) {
      if (!item.isGamepadRemap && item.sourceLabel.toLowerCase() == normalized) {
        return item;
      }
    }
    return null;
  }



  /// Procesa el movimiento del stick derecho en modo mouse, aplicando sensibilidad y curva de precisión.
  void processRightStickMouse({
    required double stickX,
    required double stickY,
    required Set<String> currentButtons,
    required MapperViewState viewState,
  }) {
    const deadzone = 0.12;
    final precisionKey = viewState.precisionTriggerKey.toLowerCase();

    final isHoldingPrecision = viewState.isPrecisionModeEnabled &&
        precisionKey.isNotEmpty &&
        resolveTargetSet(currentButtons, viewState.bindings)
            .contains(precisionKey);

    final sensitivity = isHoldingPrecision
        ? viewState.precisionSensitivity
        : viewState.mouseSensitivity;

    double applyCurve(double axis) {
      final abs = axis.abs();
      if (abs <= deadzone) return 0.0;
      final normalized = (abs - deadzone) / (1.0 - deadzone);
      return (normalized * normalized) * axis.sign;
    }

    final dx = (applyCurve(stickX) * sensitivity).round();
    final dy = (applyCurve(stickY) * sensitivity).round();
    if (dx != 0 || dy != 0) _sendInput.sendMouseMove(dx, dy);
  }



  /// Libera las teclas asociadas a un botón específico.
  void releaseKeysForButton(String buttonCode) {
    final heldKeys = _activeHeldKeys.remove(buttonCode.toLowerCase());
    if (heldKeys != null && heldKeys.isNotEmpty) {
      _sendInput.sendKeysUp(heldKeys);
    }
  }



  /// Libera todas las teclas que el servicio mantiene presionadas.
  void releaseAllHeldKeys() {
    _tapHold.releaseAll(onHoldEnd: (holdTarget) => _injectUp([holdTarget]));
    for (final keys in _activeHeldKeys.values) {
      if (keys.isNotEmpty) _sendInput.sendKeysUp(keys);
    }
    _activeHeldKeys.clear();
  }



  /// Inyecta las teclas hacia abajo asociadas a un botón específico.
  void _injectDown(String button, List<String> targets) {
    if (targets.length == 1 && _mouseTargets.containsKey(targets.first)) {
      _sendInput.sendMouseButton(_mouseTargets[targets.first]!, isDown: true);
    } else {
      _sendInput.sendKeysDown(targets);
    }
    _activeHeldKeys[button] = targets;
  }



  /// Inyecta las teclas hacia arriba asociadas a un botón específico.
  void _injectUp(List<String> targets) {
    if (targets.length == 1 && _mouseTargets.containsKey(targets.first)) {
      _sendInput.sendMouseButton(_mouseTargets[targets.first]!, isDown: false);
    } else {
      _sendInput.sendKeysUp(targets);
    }
  }



  /// Realiza un toque rápido (down+up) de la tecla o botón especificado.
  void tapKey(String target) {
    final key = target.trim().toLowerCase();
    if (key.isEmpty) return;

    if (_mouseTargets.containsKey(key)) {
      _sendInput.sendMouseButton(_mouseTargets[key]!, isDown: true);
      _sendInput.sendMouseButton(_mouseTargets[key]!, isDown: false);
    } else {
      _sendInput.sendKeysDown([key]);
      _sendInput.sendKeysUp([key]);
    }
  }
}