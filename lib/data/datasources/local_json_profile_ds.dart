import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/controller_profile_model.dart';

/// Fuente de datos local para persistir perfiles de PadBind como archivos .json.
class LocalJsonProfileDataSource {

  LocalJsonProfileDataSource({this._customDirectoryPath});

  final String? _customDirectoryPath;
  static const _encoder = JsonEncoder.withIndent('  ');

  /// Resuelve y crea (si no existe) la carpeta donde viven los perfiles .json.
  Future<Directory> getProfilesDirectory() async {
    final basePath = _customDirectoryPath ??
        p.join((await getApplicationDocumentsDirectory()).path, 'PadBind', 'profiles');
    final dir = Directory(basePath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Lista todos los perfiles válidos encontrados en la carpeta local.
  Future<List<ControllerProfileModel>> loadAll() async {
    final dir = await getProfilesDirectory();
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => p.extension(f.path).toLowerCase() == '.json')
        .toList();

    final profiles = <ControllerProfileModel>[];
    for (final file in files) {
      try {
        final raw = await file.readAsString();
        final jsonMap = jsonDecode(raw) as Map<String, dynamic>;
        profiles.add(ControllerProfileModel.fromJson(jsonMap));
      } catch (_) {
        // Ignoramos archivos JSON corruptos o ajenos a PadBind
      }
    }

    profiles.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return profiles;
  }

  /// Guarda (o sobrescribe) un perfil en un archivo .json legible.
  Future<File> save(ControllerProfileModel profile) async {
    final dir = await getProfilesDirectory();
    final fileName = '${_sanitizeFileName(profile.name)}.json';
    final file = File(p.join(dir.path, fileName));
    final content = _encoder.convert(profile.toJson());
    return file.writeAsString(content);
  }


  /// Importa un archivo .json externo copiándolo dentro de la carpeta de perfiles.
  Future<ControllerProfileModel> importFromFile(String sourcePath) async {
    final sourceFile = File(sourcePath);
    final raw = await sourceFile.readAsString();
    final jsonMap = jsonDecode(raw) as Map<String, dynamic>;
    final profile = ControllerProfileModel.fromJson(jsonMap);
    await save(profile);
    return profile;
  }

  /// Exporta un perfil hacia una ruta elegida por el usuario.
  Future<File> exportToFile(
    ControllerProfileModel profile,
    String destinationPath,
  ) async {
    final file = File(destinationPath);
    final content = _encoder.convert(profile.toJson());
    return file.writeAsString(content);
  }

  String _sanitizeFileName(String name) {
    final lower = name.trim().toLowerCase();
    final cleaned = lower.replaceAll(RegExp(r'[^a-z0-9_\-]+'), '_');
    final trimmed = cleaned.replaceAll(RegExp(r'^_+|_+$'), '');
    return trimmed.isEmpty ? 'perfil' : trimmed;
  }

  /// Carga todos los perfiles contenidos en un archivo JSON de paquete (sin copiar nada).
  /// Soporta tanto una lista `{"profiles": [...]}` como un perfil individual `{...}`.
  Future<List<ControllerProfileModel>> loadBundleFromFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return const [];

    final raw = await file.readAsString();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;

    if (decoded.containsKey('profiles') && decoded['profiles'] is List) {
      final list = decoded['profiles'] as List<dynamic>;
      return list
          .map((e) => ControllerProfileModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return [ControllerProfileModel.fromJson(decoded)];
  }

  /// Actualiza únicamente [profile] dentro de [filePath] sin borrar otros perfiles.
  /// Si el perfil no existe en el archivo, lo agrega.
  Future<void> upsertProfileInBundle(
    String filePath,
    ControllerProfileModel profile,
  ) async {
    final currentList = await loadBundleFromFile(filePath);
    final updatedList = List<ControllerProfileModel>.from(currentList);

    final idx = updatedList.indexWhere((p) => p.id == profile.id);
    if (idx >= 0) {
      updatedList[idx] = profile;
    } else {
      updatedList.add(profile);
    }

    await saveBundleToFile(filePath, updatedList);
  }

  /// Escribe una lista seleccionada de perfiles en un archivo JSON.
  Future<File> saveBundleToFile(
    String filePath,
    List<ControllerProfileModel> profiles,
  ) async {
    final file = File(filePath);
    final payload = {
      'schemaVersion': 2,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      'profiles': profiles.map((p) => p.toJson()).toList(),
    };
    return file.writeAsString(_encoder.convert(payload));
  }
}