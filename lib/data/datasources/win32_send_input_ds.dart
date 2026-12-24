import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';
import '../../core/constants/win32_key_codes.dart';

/// Fuente de datos que inyecta eventos reales de teclado y mouse mediante Win32 SendInput.
class Win32SendInputDataSource {

  static const int xbutton1 = 0x0001;
  static const int xbutton2 = 0x0002;
  static const Set<int> _extendedKeys = {
    VK_UP,
    VK_DOWN,
    VK_LEFT,
    VK_RIGHT,
    VK_INSERT,
    VK_DELETE,
    VK_HOME,
    VK_END,
    VK_PRIOR,
    VK_NEXT,
    VK_RCONTROL,
    VK_RMENU,
  };

  /// Presiona una tecla o combinación (ej. ["ctrl", "c"]) manteniéndola abajo.
  void sendKeysDown(List<String> keys) {
    final codes = Win32KeyCodes.resolveAll(keys);
    if (codes.isEmpty) return;
    _sendKeyboardBatch(codes, isKeyUp: false);
  }

  /// Suelta una tecla o combinación en orden inverso (ej. primero "c", luego "ctrl").
  void sendKeysUp(List<String> keys) {
    final codes = Win32KeyCodes.resolveAll(keys).reversed.toList();
    if (codes.isEmpty) return;
    _sendKeyboardBatch(codes, isKeyUp: true);
  }

  /// Pulsa y suelta inmediatamente una tecla o combinación.
  void tapKeyCombo(List<String> keys) {
    sendKeysDown(keys);
    sendKeysUp(keys);
  }

  /// Mueve el cursor de forma relativa (ideal para stick derecho como cámara/mouse).
  void sendMouseMove(int deltaX, int deltaY) {
    if (deltaX == 0 && deltaY == 0) return;

    final input = calloc<INPUT>();
    try {
      input.ref.type = INPUT_MOUSE;
      input.ref.mi.dx = deltaX;
      input.ref.mi.dy = deltaY;
      input.ref.mi.dwFlags = MOUSEEVENTF_MOVE;
      SendInput(1, input, ffi.sizeOf<INPUT>());
    } finally {
      calloc.free(input);
    }
  }

  /// Presiona o suelta un botón del mouse (left, right, middle, x1, x2).
  void sendMouseButton(String button, {required bool isDown}) {
    final flags = switch (button.toLowerCase()) {
      'left' => isDown ? MOUSEEVENTF_LEFTDOWN : MOUSEEVENTF_LEFTUP,
      'right' => isDown ? MOUSEEVENTF_RIGHTDOWN : MOUSEEVENTF_RIGHTUP,
      'middle' => isDown ? MOUSEEVENTF_MIDDLEDOWN : MOUSEEVENTF_MIDDLEUP,
      'x1' => isDown ? MOUSEEVENTF_XDOWN : MOUSEEVENTF_XUP,
      'x2' => isDown ? MOUSEEVENTF_XDOWN : MOUSEEVENTF_XUP,
      _ => null,
    };  

    if (flags == null) return;

    final input = calloc<INPUT>();
    try {
      input.ref.type = INPUT_MOUSE;
      input.ref.mi.dwFlags = flags;
      
      if (button == 'x1') input.ref.mi.mouseData = xbutton1;
      if (button == 'x2') input.ref.mi.mouseData = xbutton2;

      SendInput(1, input, ffi.sizeOf<INPUT>());
    } finally {
      calloc.free(input);
    }
  }

  /// Desplaza la rueda del mouse (positive = arriba, negative = abajo).
  void sendMouseWheel(int steps) {
    if (steps == 0) return;

    final input = calloc<INPUT>();
    try {
      input.ref.type = INPUT_MOUSE;
      input.ref.mi.dwFlags = MOUSEEVENTF_WHEEL;
      input.ref.mi.mouseData = steps * 120;
      
      SendInput(1, input, ffi.sizeOf<INPUT>());
    } finally {
      calloc.free(input);
    }
  }

  void _sendKeyboardBatch(List<int> vkCodes, {required bool isKeyUp}) {
    final count = vkCodes.length;
    final inputs = calloc<INPUT>(count);

    try {
      for (var i = 0; i < count; i++) {
        final vk = vkCodes[i];
        
        var flags = KEYEVENTF_SCANCODE | (isKeyUp ? KEYEVENTF_KEYUP : 0);
        
        if (_extendedKeys.contains(vk)) {
          flags |= KEYEVENTF_EXTENDEDKEY;
        }

        final ref = inputs[i];
        ref.type = INPUT_KEYBOARD;
        ref.ki.wVk = 0;
        ref.ki.wScan = MapVirtualKey(vk, MAPVK_VK_TO_VSC);
        ref.ki.dwFlags = flags;
      }
      SendInput(count, inputs, ffi.sizeOf<INPUT>());
    } finally {
      calloc.free(inputs);
    }
  }
}