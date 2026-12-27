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

  int _selectedIndex = -1;
  int get activeIndex => _selectedIndex;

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

    _applySwitchHints();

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
  GamepadState poll({
    double stickDeadzone = 0.45,
    double triggerThreshold = 0.35,
  }) {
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

    final leftX = _normalizeStick(_sdl.gameControllerGetAxis(handle, SdlAxis.leftX));
    final leftY = _normalizeStick(_sdl.gameControllerGetAxis(handle, SdlAxis.leftY));
    final rightX = _normalizeStick(_sdl.gameControllerGetAxis(handle, SdlAxis.rightX));
    final rightY = _normalizeStick(_sdl.gameControllerGetAxis(handle, SdlAxis.rightY));
    final triggerL = _normalizeTrigger(_sdl.gameControllerGetAxis(handle, SdlAxis.triggerLeft));
    final triggerR = _normalizeTrigger(_sdl.gameControllerGetAxis(handle, SdlAxis.triggerRight));

    // Gatillos como entradas digitales
    if (triggerL >= triggerThreshold) pressed.add('left_trigger');
    if (triggerR >= triggerThreshold) pressed.add('right_trigger');

    // Palanca izquierda como 4 direcciones digitales (ideal para WASD)
    if (leftY <= -stickDeadzone) pressed.add('ls_up');
    if (leftY >= stickDeadzone) pressed.add('ls_down');
    if (leftX <= -stickDeadzone) pressed.add('ls_left');
    if (leftX >= stickDeadzone) pressed.add('ls_right');

    // Palanca derecha como 4 direcciones digitales (ideal para movimientos del ratón)
    if (rightY <= -stickDeadzone) pressed.add('rs_up');
    if (rightY >= stickDeadzone) pressed.add('rs_down');
    if (rightX <= -stickDeadzone) pressed.add('rs_left');
    if (rightX >= stickDeadzone) pressed.add('rs_right');

    return GamepadState(
      isConnected: true,
      deviceName: _deviceName,
      pressedButtons: pressed,
      leftStickX: leftX,
      leftStickY: leftY,
      rightStickX: rightX,
      rightStickY: rightY,
      leftTrigger: triggerL,
      rightTrigger: triggerR,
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

  /// Lista todos los mandos compatibles conectados en este momento.
  List<ConnectedControllerInfo> listControllers() {
    _sdl.gameControllerUpdate();
    final total = _sdl.numJoysticks();
    final result = <ConnectedControllerInfo>[];

    for (var i = 0; i < total; i++) {
      if (_sdl.isGameController(i) == 1) {
        final ptr = _sdl.gameControllerNameForIndex(i);
        final name = ptr == ffi.nullptr ? 'Mando $i' : ptr.toDartString();
        result.add(ConnectedControllerInfo(index: i, name: name));
      }
    }
    return result;
  }

  /// Cierra el mando actual y abre el mando en [index].
  bool selectController(int index) {
    if (_controller != null && _controller != ffi.nullptr) {
      _sdl.gameControllerClose(_controller!);
      _controller = null;
    }

    final handle = _sdl.gameControllerOpen(index);
    if (handle == ffi.nullptr) {
      _selectedIndex = -1;
      _deviceName = 'Sin mando';
      return false;
    }

    _controller = handle;
    _selectedIndex = index;
    final ptr = _sdl.gameControllerName(handle);
    _deviceName = ptr == ffi.nullptr ? 'Mando $index' : ptr.toDartString();
    return true;
  }

  /// Aplica las configuraciones específicas para los Joy-Con de Nintendo Switch.
  void _applySwitchHints() {
    final hints = {
      'SDL_JOYSTICK_HIDAPI_JOY_CONS': '1',
      'SDL_JOYSTICK_HIDAPI_COMBINE_JOY_CONS': '1',
      'SDL_JOYSTICK_HIDAPI_VERTICAL_JOY_CONS': '1',
    };

    final valOne = '1'.toNativeUtf8();
    try {
      for (final entry in hints.entries) {
        final keyPtr = entry.key.toNativeUtf8();
        _sdl.setHint(keyPtr, valOne);
        calloc.free(keyPtr);
      }
    } finally {
      calloc.free(valOne);
    }
  }
}



class ConnectedControllerInfo {
  const ConnectedControllerInfo({
    required this.index,
    required this.name,
  });

  final int index;
  final String name;
}