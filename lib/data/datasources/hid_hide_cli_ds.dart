import 'dart:io';

/// Fuente de datos para controlar HidHide CLI desde PadBind.
/// Permite ocultar el mando físico a los juegos (mientras PadBind sí lo ve)
/// y restaurarlo automáticamente al desactivar el switch o cerrar la app.
class HidHideCliDataSource {
  HidHideCliDataSource({
    this.cliPath =
        r'C:\Program Files\Nefarius Software Solutions\HidHide\x64\HidHideCLI.exe',
  });

  final String cliPath;

  /// Comprueba si HidHideCLI.exe está instalado en el sistema.
  bool get isInstalled => File(cliPath).existsSync();

  /// Activa el ocultamiento global de dispositivos agregados a la lista de HidHide.
  Future<bool> enableCloak() async {
    if (!isInstalled) return false;
    final result = await _run(['--cloak-on']);
    return result.exitCode == 0;
  }

  /// Desactiva el ocultamiento global (restaura el mando para todo el sistema).
  Future<bool> disableCloak() async {
    if (!isInstalled) return false;
    final result = await _run(['--cloak-off']);
    return result.exitCode == 0;
  }

  /// Agrega el ejecutable de PadBind a la lista blanca (para que SDL2 sí vea el mando).
  Future<bool> registerCurrentAppInWhitelist() async {
    if (!isInstalled) return false;
    final exePath = Platform.resolvedExecutable;
    final result = await _run(['--app-reg', exePath]);
    return result.exitCode == 0;
  }

  /// Agrega un dispositivo (por instance ID de Windows) a la lista de ocultos.
  Future<bool> hideDevice(String deviceInstanceId) async {
    if (!isInstalled) return false;
    final result = await _run(['--dev-hide', deviceInstanceId]);
    return result.exitCode == 0;
  }

  /// Quita un dispositivo de la lista de ocultos.
  Future<bool> unhideDevice(String deviceInstanceId) async {
    if (!isInstalled) return false;
    final result = await _run(['--dev-unhide', deviceInstanceId]);
    return result.exitCode == 0;
  }

  /// Restaura el mando de forma segura (ideal para llamar en close() de MapperBloc).
  Future<void> restoreOnExit() async {
    if (!isInstalled) return;
    await disableCloak();
  }

  Future<ProcessResult> _run(List<String> args) {
    return Process.run(cliPath, args, runInShell: false);
  }
}