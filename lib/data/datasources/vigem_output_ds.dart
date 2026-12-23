import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import '../../domain/entities/gamepad_state.dart';
import '../../presentation/contracts/mapper_view_model.dart';

/// Códigos de botones de XUSB_REPORT (Xbox 360).
abstract class _XusbButton {
  static const int dpadUp = 0x0001;
  static const int dpadDown = 0x0002;
  static const int dpadLeft = 0x0004;
  static const int dpadRight = 0x0008;
  static const int start = 0x0010;
  static const int back = 0x0020;
  static const int leftThumb = 0x0040;
  static const int rightThumb = 0x0080;
  static const int leftShoulder = 0x0100;
  static const int rightShoulder = 0x0200;
  static const int guide = 0x0400;
  static const int a = 0x1000;
  static const int b = 0x2000;
  static const int x = 0x4000;
  static const int y = 0x8000;
}

/// Struct nativo XUSB_REPORT esperado por vigem_target_x360_update.
final class _XusbReport extends ffi.Struct {
  @ffi.Uint16()
  external int wButtons;

  @ffi.Uint8()
  external int bLeftTrigger;

  @ffi.Uint8()
  external int bRightTrigger;

  @ffi.Int16()
  external int sThumbLX;

  @ffi.Int16()
  external int sThumbLY;

  @ffi.Int16()
  external int sThumbRX;

  @ffi.Int16()
  external int sThumbRY;
}

// Firmas C -> Dart de ViGEmClient.dll
typedef _VigemAllocC = ffi.Pointer<ffi.Void> Function();
typedef _VigemAllocDart = ffi.Pointer<ffi.Void> Function();

typedef _VigemFreeC = ffi.Void Function(ffi.Pointer<ffi.Void> vigem);
typedef _VigemFreeDart = void Function(ffi.Pointer<ffi.Void> vigem);

typedef _VigemConnectC = ffi.Uint32 Function(ffi.Pointer<ffi.Void> vigem);
typedef _VigemConnectDart = int Function(ffi.Pointer<ffi.Void> vigem);

typedef _VigemDisconnectC = ffi.Void Function(ffi.Pointer<ffi.Void> vigem);
typedef _VigemDisconnectDart = void Function(ffi.Pointer<ffi.Void> vigem);

typedef _VigemTargetX360AllocC = ffi.Pointer<ffi.Void> Function();
typedef _VigemTargetX360AllocDart = ffi.Pointer<ffi.Void> Function();

typedef _VigemTargetFreeC = ffi.Void Function(ffi.Pointer<ffi.Void> target);
typedef _VigemTargetFreeDart = void Function(ffi.Pointer<ffi.Void> target);

typedef _VigemTargetAddC = ffi.Uint32 Function(
  ffi.Pointer<ffi.Void> vigem,
  ffi.Pointer<ffi.Void> target,
);
typedef _VigemTargetAddDart = int Function(
  ffi.Pointer<ffi.Void> vigem,
  ffi.Pointer<ffi.Void> target,
);

typedef _VigemTargetRemoveC = ffi.Uint32 Function(
  ffi.Pointer<ffi.Void> vigem,
  ffi.Pointer<ffi.Void> target,
);
typedef _VigemTargetRemoveDart = int Function(
  ffi.Pointer<ffi.Void> vigem,
  ffi.Pointer<ffi.Void> target,
);

typedef _VigemTargetX360UpdateC = ffi.Uint32 Function(
  ffi.Pointer<ffi.Void> vigem,
  ffi.Pointer<ffi.Void> target,
  _XusbReport report,
);
typedef _VigemTargetX360UpdateDart = int Function(
  ffi.Pointer<ffi.Void> vigem,
  ffi.Pointer<ffi.Void> target,
  _XusbReport report,
);

/// Fuente de datos que emula un mando virtual de Xbox 360 mediante ViGEmClient.dll.
class ViGEmOutputDataSource {
  ViGEmOutputDataSource({String dllPath = 'ViGEmClient.dll'})
      : _lib = ffi.DynamicLibrary.open(dllPath) {
    _alloc = _lib.lookupFunction<_VigemAllocC, _VigemAllocDart>('vigem_alloc');
    _free = _lib.lookupFunction<_VigemFreeC, _VigemFreeDart>('vigem_free');
    _connect = _lib.lookupFunction<_VigemConnectC, _VigemConnectDart>('vigem_connect');
    _disconnect = _lib.lookupFunction<_VigemDisconnectC, _VigemDisconnectDart>('vigem_disconnect');
    _targetX360Alloc = _lib.lookupFunction<_VigemTargetX360AllocC, _VigemTargetX360AllocDart>('vigem_target_x360_alloc');
    _targetFree = _lib.lookupFunction<_VigemTargetFreeC, _VigemTargetFreeDart>('vigem_target_free');
    _targetAdd = _lib.lookupFunction<_VigemTargetAddC, _VigemTargetAddDart>('vigem_target_add');
    _targetRemove = _lib.lookupFunction<_VigemTargetRemoveC, _VigemTargetRemoveDart>('vigem_target_remove');
    _x360Update = _lib.lookupFunction<_VigemTargetX360UpdateC, _VigemTargetX360UpdateDart>('vigem_target_x360_update');
  }

  final ffi.DynamicLibrary _lib;
  late final _VigemAllocDart _alloc;
  late final _VigemFreeDart _free;
  late final _VigemConnectDart _connect;
  late final _VigemDisconnectDart _disconnect;
  late final _VigemTargetX360AllocDart _targetX360Alloc;
  late final _VigemTargetFreeDart _targetFree;
  late final _VigemTargetAddDart _targetAdd;
  late final _VigemTargetRemoveDart _targetRemove;
  late final _VigemTargetX360UpdateDart _x360Update;

  ffi.Pointer<ffi.Void>? _client;
  ffi.Pointer<ffi.Void>? _target;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  static const Map<String, int> _buttonBits = {
    'south': _XusbButton.a,
    'east': _XusbButton.b,
    'west': _XusbButton.x,
    'north': _XusbButton.y,
    'left_shoulder': _XusbButton.leftShoulder,
    'right_shoulder': _XusbButton.rightShoulder,
    'back': _XusbButton.back,
    'start': _XusbButton.start,
    'guide': _XusbButton.guide,
    'left_stick_click': _XusbButton.leftThumb,
    'right_stick_click': _XusbButton.rightThumb,
    'dpad_up': _XusbButton.dpadUp,
    'dpad_down': _XusbButton.dpadDown,
    'dpad_left': _XusbButton.dpadLeft,
    'dpad_right': _XusbButton.dpadRight,
  };

  /// Conecta el cliente ViGEm y enchufa un mando virtual de Xbox 360.
  /// Devuelve true si Windows lo reconoció correctamente (código VIGEM_ERROR_NONE = 0x20000000).
  bool connectVirtualX360() {
    if (_isConnected) return true;

    final client = _alloc();
    if (client == ffi.nullptr) return false;

    final connectResult = _connect(client);
    if (connectResult != 0x20000000) {
      _free(client);
      return false;
    }

    final target = _targetX360Alloc();
    final addResult = _targetAdd(client, target);
    if (addResult != 0x20000000) {
      _targetFree(target);
      _disconnect(client);
      _free(client);
      return false;
    }

    _client = client;
    _target = target;
    _isConnected = true;
    return true;
  }

  /// Envía el estado del mando físico al Xbox 360 virtual aplicando los re-mapeos activos.
  void sendReport(GamepadState pad, List<BindingRowItem> bindings) {
    if (!_isConnected || _client == null || _target == null) return;

    final reportPtr = calloc<_XusbReport>();
    try {
      final remaps = <String, String>{};
      for (final b in bindings) {
        if (b.isGamepadRemap) {
          remaps[b.sourceLabel.toLowerCase()] = b.targetLabel.toLowerCase();
        }
      }

      var buttonMask = 0;
      for (final physical in pad.pressedButtons) {
        final mapped = remaps[physical.toLowerCase()] ?? physical.toLowerCase();
        final bit = _buttonBits[mapped];
        if (bit != null) {
          buttonMask |= bit;
        }
      }

      final report = reportPtr.ref;
      report.wButtons = buttonMask;
      report.bLeftTrigger = (pad.leftTrigger * 255).round().clamp(0, 255);
      report.bRightTrigger = (pad.rightTrigger * 255).round().clamp(0, 255);
      report.sThumbLX = (pad.leftStickX * 32767).round().clamp(-32768, 32767);
      // XInput usa el eje Y invertido respecto a SDL2
      report.sThumbLY = (-pad.leftStickY * 32767).round().clamp(-32768, 32767);
      report.sThumbRX = (pad.rightStickX * 32767).round().clamp(-32768, 32767);
      report.sThumbRY = (-pad.rightStickY * 32767).round().clamp(-32768, 32767);

      _x360Update(_client!, _target!, report);
    } finally {
      calloc.free(reportPtr);
    }
  }

  /// Desenchufa el mando virtual y libera la memoria de ViGEmClient.
  void dispose() {
    if (_client != null && _target != null) {
      _targetRemove(_client!, _target!);
      _targetFree(_target!);
      _target = null;
    }
    if (_client != null) {
      _disconnect(_client!);
      _free(_client!);
      _client = null;
    }
    _isConnected = false;
  }
}