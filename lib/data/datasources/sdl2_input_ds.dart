import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import '../../domain/entities/gamepad_state.dart';
import 'sdl2_bindings.dart';

/// Fuente de datos que lee un mando conectado mediante SDL2.dll.
class Sdl2InputDataSource {
  Sdl2InputDataSource({Sdl2Bindings? bindings})
      : _sdl = bindings ?? Sdl2Bindings.open();

  final Sdl2Bindings _sdl;
  ffi.Pointer<ffi.Void>? _controller;
  String? _deviceName;
  bool _initialized = false;

  /// Mapa de botones estándar SDL2 -> nombres neutrales del esquema JSON.
  static const Map<int, String> _buttonMap = {
    SdlButton.a: 'south',
    SdlButton.b: 'east',
    SdlButton.x: 'west',
    SdlButton.y: 'north',
    SdlButton.back: 'back',
    SdlButton.guide: 'guide',
    SdlButton.start: 'start',
    SdlButton.leftStick: 'left_stick_click',
    SdlButton.rightStick: 'right_stick_click',
    SdlButton.leftShoulder: 'left_shoulder',
    SdlButton.rightShoulder: 'right_shoulder',
    SdlButton.dpadUp: 'dpad_up',
    SdlButton.dpadDown: 'dpad_down',
    SdlButton.dpadLeft: 'dpad_left',
    SdlButton.dpadRight: 'dpad_right',
  };

  /// Inicializa el subsistema GameController de SDL2.
  bool init() {
    if (_initialized) return true;
    final result = _sdl.init(sdlInitGameController);
    _initialized = result == 0;
    return _initialized;
  }

  /// Intenta abrir el primer mando compatible conectado.
  bool connectFirstAvailable() {
    if (!_initialized && !init()) return false;
    if (_controller != null) return true;

    final total = _sdl.numJoysticks();
    for (var i = 0; i < total; i++) {
      if (_sdl.isGameController(i) == 1) {
        final handle = _sdl.gameControllerOpen(i);
        if (handle != ffi.nullptr) {
          _controller = handle;
          final namePtr = _sdl.gameControllerName(handle);
          _deviceName =
              namePtr != ffi.nullptr ? namePtr.toDartString() : 'Mando SDL2';
          return true;
        }
      }
    }
    return false;
  }

  /// Actualiza SDL2 y devuelve el snapshot actual del mando.
  GamepadState poll() {
    if (!_initialized && !init()) return GamepadState.disconnected;

    _sdl.gameControllerUpdate();

    if (_controller == null && !connectFirstAvailable()) {
      return GamepadState.disconnected;
    }

    final handle = _controller!;
    final pressed = <String>{};

    _buttonMap.forEach((sdlId, code) {
      if (_sdl.gameControllerGetButton(handle, sdlId) == 1) {
        pressed.add(code);
      }
    });

    return GamepadState(
      isConnected: true,
      deviceName: _deviceName,
      pressedButtons: pressed,
      leftStickX: _normalizeStick(_sdl.gameControllerGetAxis(handle, SdlAxis.leftX)),
      leftStickY: _normalizeStick(_sdl.gameControllerGetAxis(handle, SdlAxis.leftY)),
      rightStickX: _normalizeStick(_sdl.gameControllerGetAxis(handle, SdlAxis.rightX)),
      rightStickY: _normalizeStick(_sdl.gameControllerGetAxis(handle, SdlAxis.rightY)),
      leftTrigger: _normalizeTrigger(_sdl.gameControllerGetAxis(handle, SdlAxis.triggerLeft)),
      rightTrigger: _normalizeTrigger(_sdl.gameControllerGetAxis(handle, SdlAxis.triggerRight)),
    );
  }

  /// Libera el mando y cierra SDL2 de forma segura.
  void dispose() {
    if (_controller != null) {
      _sdl.gameControllerClose(_controller!);
      _controller = null;
      _deviceName = null;
    }
    if (_initialized) {
      _sdl.quit();
      _initialized = false;
    }
  }

  double _normalizeStick(int raw) => (raw / 32767.0).clamp(-1.0, 1.0);
  double _normalizeTrigger(int raw) => (raw / 32767.0).clamp(0.0, 1.0);
}