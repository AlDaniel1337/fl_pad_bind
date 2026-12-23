/// Snapshot inmutable del estado actual de un mando.
class GamepadState {
  const GamepadState({
    this.isConnected = false,
    this.deviceName,
    this.pressedButtons = const {},
    this.leftStickX = 0.0,
    this.leftStickY = 0.0,
    this.rightStickX = 0.0,
    this.rightStickY = 0.0,
    this.leftTrigger = 0.0,
    this.rightTrigger = 0.0,
  });

  final bool isConnected;
  final String? deviceName;

  /// Códigos posicionales neutrales: south, east, west, north, dpad_up, etc.
  final Set<String> pressedButtons;

  /// Ejes normalizados en rango [-1.0, 1.0].
  final double leftStickX;
  final double leftStickY;
  final double rightStickX;
  final double rightStickY;

  /// Gatillos normalizados en rango [0.0, 1.0].
  final double leftTrigger;
  final double rightTrigger;

  static const GamepadState disconnected = GamepadState();
}