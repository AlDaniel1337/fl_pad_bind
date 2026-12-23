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

  /// Elimina el archivo .json correspondiente al perfil.
  Future<void> deleteByProfile(ControllerProfileModel profile) async {
    final dir = await getProfilesDirectory();
    final file = File(p.join(dir.path, '${_sanitizeFileName(profile.name)}.json'));
    if (await file.exists()) {
      await file.delete();
    }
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
}