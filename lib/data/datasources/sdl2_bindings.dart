import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';

/// Bandera de SDL2 para inicializar el subsistema GameController.
const int sdlInitGameController = 0x00002000;

/// Ejes estándar de SDL_GameControllerAxis.
abstract class SdlAxis {
  static const int leftX = 0;
  static const int leftY = 1;
  static const int rightX = 2;
  static const int rightY = 3;
  static const int triggerLeft = 4;
  static const int triggerRight = 5;
}

/// Botones estándar de SDL_GameControllerButton.
abstract class SdlButton {
  static const int a = 0; // south
  static const int b = 1; // east
  static const int x = 2; // west
  static const int y = 3; // north
  static const int back = 4;
  static const int guide = 5;
  static const int start = 6;
  static const int leftStick = 7;
  static const int rightStick = 8;
  static const int leftShoulder = 9;
  static const int rightShoulder = 10;
  static const int dpadUp = 11;
  static const int dpadDown = 12;
  static const int dpadLeft = 13;
  static const int dpadRight = 14;
}

// Tipos nativos de C -> Dart
typedef _SdlInitC = ffi.Int32 Function(ffi.Uint32 flags);
typedef _SdlInitDart = int Function(int flags);

typedef _SdlQuitC = ffi.Void Function();
typedef _SdlQuitDart = void Function();

typedef _SdlNumJoysticksC = ffi.Int32 Function();
typedef _SdlNumJoysticksDart = int Function();

typedef _SdlIsGameControllerC = ffi.Int32 Function(ffi.Int32 joystickIndex);
typedef _SdlIsGameControllerDart = int Function(int joystickIndex);

typedef _SdlGameControllerOpenC = ffi.Pointer<ffi.Void> Function(
  ffi.Int32 joystickIndex,
);
typedef _SdlGameControllerOpenDart = ffi.Pointer<ffi.Void> Function(
  int joystickIndex,
);

typedef _SdlGameControllerCloseC = ffi.Void Function(
  ffi.Pointer<ffi.Void> gameController,
);
typedef _SdlGameControllerCloseDart = void Function(
  ffi.Pointer<ffi.Void> gameController,
);

typedef _SdlGameControllerNameC = ffi.Pointer<Utf8> Function(
  ffi.Pointer<ffi.Void> gameController,
);
typedef _SdlGameControllerNameDart = ffi.Pointer<Utf8> Function(
  ffi.Pointer<ffi.Void> gameController,
);

typedef _SdlGameControllerUpdateC = ffi.Void Function();
typedef _SdlGameControllerUpdateDart = void Function();

typedef _SdlGameControllerGetButtonC = ffi.Uint8 Function(
  ffi.Pointer<ffi.Void> gameController,
  ffi.Int32 button,
);
typedef _SdlGameControllerGetButtonDart = int Function(
  ffi.Pointer<ffi.Void> gameController,
  int button,
);

typedef _SdlGameControllerGetAxisC = ffi.Int16 Function(
  ffi.Pointer<ffi.Void> gameController,
  ffi.Int32 axis,
);
typedef _SdlGameControllerGetAxisDart = int Function(
  ffi.Pointer<ffi.Void> gameController,
  int axis,
);

typedef _SdlGameControllerNameForIndexC = ffi.Pointer<Utf8> Function(
  ffi.Int32 joystickIndex,
);
typedef _SdlGameControllerNameForIndexDart = ffi.Pointer<Utf8> Function(
  int joystickIndex,
);

typedef _SdlSetHintC = ffi.Int32 Function(
  ffi.Pointer<Utf8> name,
  ffi.Pointer<Utf8> value,
);
typedef _SdlSetHintDart = int Function(
  ffi.Pointer<Utf8> name,
  ffi.Pointer<Utf8> value,
);

/// Wrapper ligero de FFI para las funciones esenciales de SDL2.dll.
class Sdl2Bindings {
  Sdl2Bindings._(this._lib)
      : init = _lib.lookupFunction<_SdlInitC, _SdlInitDart>('SDL_Init'),
        quit = _lib.lookupFunction<_SdlQuitC, _SdlQuitDart>('SDL_Quit'),
        numJoysticks = _lib.lookupFunction<_SdlNumJoysticksC, _SdlNumJoysticksDart>(
          'SDL_NumJoysticks',
        ),
        isGameController = _lib.lookupFunction<_SdlIsGameControllerC, _SdlIsGameControllerDart>(
          'SDL_IsGameController',
        ),
        gameControllerOpen = _lib.lookupFunction<_SdlGameControllerOpenC, _SdlGameControllerOpenDart>(
          'SDL_GameControllerOpen',
        ),
        gameControllerClose = _lib.lookupFunction<_SdlGameControllerCloseC, _SdlGameControllerCloseDart>(
          'SDL_GameControllerClose',
        ),
        gameControllerName = _lib.lookupFunction<_SdlGameControllerNameC, _SdlGameControllerNameDart>(
          'SDL_GameControllerName',
        ),
        gameControllerUpdate = _lib.lookupFunction<_SdlGameControllerUpdateC, _SdlGameControllerUpdateDart>(
          'SDL_GameControllerUpdate',
        ),
        gameControllerGetButton = _lib.lookupFunction<_SdlGameControllerGetButtonC, _SdlGameControllerGetButtonDart>(
          'SDL_GameControllerGetButton',
        ),
        gameControllerGetAxis = _lib.lookupFunction<_SdlGameControllerGetAxisC, _SdlGameControllerGetAxisDart>(
          'SDL_GameControllerGetAxis',
        ),
        gameControllerNameForIndex = _lib.lookupFunction<
            _SdlGameControllerNameForIndexC,
            _SdlGameControllerNameForIndexDart>(
          'SDL_GameControllerNameForIndex',
        ),
        setHint = _lib.lookupFunction<
            _SdlSetHintC,
            _SdlSetHintDart>(
          'SDL_SetHint'
        );

  final ffi.DynamicLibrary _lib;

  factory Sdl2Bindings.open({String dllPath = 'SDL2.dll'}) {
    return Sdl2Bindings._(ffi.DynamicLibrary.open(dllPath));
  }

  final _SdlInitDart init;
  final _SdlQuitDart quit;
  final _SdlNumJoysticksDart numJoysticks;
  final _SdlIsGameControllerDart isGameController;
  final _SdlGameControllerOpenDart gameControllerOpen;
  final _SdlGameControllerCloseDart gameControllerClose;
  final _SdlGameControllerNameDart gameControllerName;
  final _SdlGameControllerUpdateDart gameControllerUpdate;
  final _SdlGameControllerGetButtonDart gameControllerGetButton;
  final _SdlGameControllerGetAxisDart gameControllerGetAxis;
  final _SdlGameControllerNameForIndexDart gameControllerNameForIndex;
  final _SdlSetHintDart setHint;
}