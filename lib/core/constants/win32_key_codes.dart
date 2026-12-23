import 'package:win32/win32.dart';

/// Mapeo entre nombres legibles (JSON / teclado virtual) y códigos Virtual-Key de Win32.
abstract class Win32KeyCodes {
  static const Map<String, int> _map = {
    // Modificadores
    'ctrl': VK_LCONTROL,
    'lctrl': VK_LCONTROL,
    'rctrl': VK_RCONTROL,
    'shift': VK_LSHIFT,
    'lshift': VK_LSHIFT,
    'rshift': VK_RSHIFT,
    'alt': VK_LMENU,
    'lalt': VK_LMENU,
    'ralt': VK_RMENU,
    'win': VK_LWIN,
    'lwin': VK_LWIN,
    'rwin': VK_RWIN,

    // Especiales / Navegación
    'space': VK_SPACE,
    'enter': VK_RETURN,
    'return': VK_RETURN,
    'esc': VK_ESCAPE,
    'escape': VK_ESCAPE,
    'tab': VK_TAB,
    'backspace': VK_BACK,
    'capslock': VK_CAPITAL,
    'delete': VK_DELETE,
    'insert': VK_INSERT,
    'home': VK_HOME,
    'end': VK_END,
    'pageup': VK_PRIOR,
    'pagedown': VK_NEXT,
    'up': VK_UP,
    'down': VK_DOWN,
    'left': VK_LEFT,
    'right': VK_RIGHT,
    'arrow up': VK_UP,
    'arrow down': VK_DOWN,
    'arrow left': VK_LEFT,
    'arrow right': VK_RIGHT,

    // Teclas de función
    'f1': VK_F1,
    'f2': VK_F2,
    'f3': VK_F3,
    'f4': VK_F4,
    'f5': VK_F5,
    'f6': VK_F6,
    'f7': VK_F7,
    'f8': VK_F8,
    'f9': VK_F9,
    'f10': VK_F10,
    'f11': VK_F11,
    'f12': VK_F12,

    // Puntuación común (layout US ANSI)
    '`': VK_OEM_3,
    '-': VK_OEM_MINUS,
    '=': VK_OEM_PLUS,
    '[': VK_OEM_4,
    ']': VK_OEM_6,
    '\\': VK_OEM_5,
    ';': VK_OEM_1,
    "'": VK_OEM_7,
    ',': VK_OEM_COMMA,
    '.': VK_OEM_PERIOD,
    '/': VK_OEM_2,
  };

  /// Convierte un nombre de tecla (ej. "w", "space", "ctrl", "f5") a su VK code.
  static int? resolve(String keyName) {
    final normalized = keyName.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    final direct = _map[normalized];
    if (direct != null) return direct;

    // Letras A-Z y dígitos 0-9 coinciden con su código ASCII en mayúsculas
    if (normalized.length == 1) {
      final codeUnit = normalized.toUpperCase().codeUnitAt(0);
      final isLetter = codeUnit >= 0x41 && codeUnit <= 0x5A; // A-Z
      final isDigit = codeUnit >= 0x30 && codeUnit <= 0x39; // 0-9
      if (isLetter || isDigit) return codeUnit;
    }

    return null;
  }

  /// Resuelve una lista de teclas (ej. ["ctrl", "c"]) a sus VK codes válidos.
  static List<int> resolveAll(List<String> keys) {
    final codes = <int>[];
    for (final k in keys) {
      final vk = resolve(k);
      if (vk != null) codes.add(vk);
    }
    return codes;
  }
}