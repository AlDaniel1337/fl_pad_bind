import 'package:pad_bind/data/models/entry_trigger_model.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/datasources/local_json_profile_ds.dart';
import '../../../../data/models/controller_profile_model.dart';
import '../../../contracts/mapper_view_model.dart';

class ProfileMemoryStore {
  ProfileMemoryStore(this._storage);

  final LocalJsonProfileDataSource _storage;
  final _uuid = const Uuid();

  List<ControllerProfileModel> _profiles = [];
  List<ControllerProfileModel> get profiles => List.unmodifiable(_profiles);

  String _activeProfileId = 'default';
  String get activeProfileId => _activeProfileId;

  String? _loadedBundlePath;
  String? get loadedBundlePath => _loadedBundlePath;


  
  /// Carga la ruta del bundle actualmente activo.
  Future<ControllerProfileModel> loadInitial(
    List<BindingRowItem> defaultBindings,
  ) async {
    _profiles = await _storage.loadAll();
    if (_profiles.isEmpty) {
      final starter = ControllerProfileModel(
        id: _uuid.v4(),
        name: 'Perfil Base',
        bindings: defaultBindings,
      );
      await _storage.save(starter);
      _profiles = [starter];
    }
    _activeProfileId = _profiles.first.id;
    return _profiles.first;
  }



  /// Establece el ID del perfil activo.
  void setActiveId(String id) => _activeProfileId = id;



  /// Guarda el perfil activo en el almacenamiento.
  Future<void> saveActive(MapperViewState viewState) async {
    final updatedModel = ControllerProfileModel(
      id: _activeProfileId,
      name: viewState.activeProfileName,
      rightStickMode: viewState.rightStickMode,
      mouseSensitivity: viewState.mouseSensitivity,
      isHidHideEnabled: viewState.isHidHideEnabled,
      quickSwitchKey: viewState.activeProfileQuickKey,
      bindings: viewState.bindings,
      isPrecisionModeEnabled: viewState.isPrecisionModeEnabled,
      precisionTriggerKey: viewState.precisionTriggerKey,
      precisionSensitivity: viewState.precisionSensitivity,
      sequences: viewState.sequences,
    );

    final idx = _profiles.indexWhere((p) => p.id == _activeProfileId);
    if (idx >= 0) {
      _profiles[idx] = updatedModel;
    } else {
      _profiles = [..._profiles, updatedModel];
    }

    if (_loadedBundlePath != null) {
      await _storage.upsertProfileInBundle(_loadedBundlePath!, updatedModel);
    }
  }



  /// Crea un nuevo perfil con el nombre especificado y lo establece como activo.
  ControllerProfileModel create(String name) {
    final created = ControllerProfileModel(
      id: _uuid.v4(),
      name: name,
      bindings: const [],
    );
    _profiles = [..._profiles, created];
    _activeProfileId = created.id;
    return created;
  }



  /// Duplica un perfil existente con un nuevo nombre.
  ControllerProfileModel duplicate(
    ControllerProfileModel source,
    String newName,
  ) {
    final copy = ControllerProfileModel(
      id: _uuid.v4(),
      name: newName,
      rightStickMode: source.rightStickMode,
      mouseSensitivity: source.mouseSensitivity,
      isHidHideEnabled: source.isHidHideEnabled,
      quickSwitchKey: '',
      bindings: List<BindingRowItem>.from(source.bindings),
      isPrecisionModeEnabled: source.isPrecisionModeEnabled,
      precisionTriggerKey: source.precisionTriggerKey,
      precisionSensitivity: source.precisionSensitivity,
      sequences: source.sequences,
    );
    _profiles = [..._profiles, copy];
    return copy;
  }



  /// Renombra un perfil existente. Devuelve el perfil renombrado o null si no se pudo renombrar.
  ControllerProfileModel? rename(String profileId, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return null;
    final idx = _profiles.indexWhere((p) => p.id == profileId);
    if (idx == -1) return null;

    final c = _profiles[idx];
    final renamed = ControllerProfileModel(
      id: c.id,
      name: trimmed,
      schemaVersion: c.schemaVersion,
      rightStickMode: c.rightStickMode,
      mouseSensitivity: c.mouseSensitivity,
      isHidHideEnabled: c.isHidHideEnabled,
      quickSwitchKey: c.quickSwitchKey,
      bindings: c.bindings,
      isPrecisionModeEnabled: c.isPrecisionModeEnabled,
      precisionTriggerKey: c.precisionTriggerKey,
      precisionSensitivity: c.precisionSensitivity,
      sequences: c.sequences,
    );
    _profiles[idx] = renamed;
    return renamed;
  }



  /// Actualiza la tecla de cambio rápido de un perfil existente. 
  /// Devuelve el perfil actualizado o null si no se encontró.
  ControllerProfileModel? updateQuickKey(String profileId, String quickKey) {
    final normalized = quickKey.trim().toLowerCase();
    final idx = _profiles.indexWhere((p) => p.id == profileId);
    if (idx == -1) return null;

    final c = _profiles[idx];
    final updated = ControllerProfileModel(
      id: c.id,
      name: c.name,
      schemaVersion: c.schemaVersion,
      rightStickMode: c.rightStickMode,
      mouseSensitivity: c.mouseSensitivity,
      isHidHideEnabled: c.isHidHideEnabled,
      quickSwitchKey: normalized,
      bindings: c.bindings,
      isPrecisionModeEnabled: c.isPrecisionModeEnabled,
      precisionTriggerKey: c.precisionTriggerKey,
      precisionSensitivity: c.precisionSensitivity,
      sequences: c.sequences,
    );
    _profiles[idx] = updated;
    return updated;
  }



  /// Actualiza el entry trigger de un perfil existente.
  ControllerProfileModel? updateEntryTrigger(
    String profileId,
    EntryTriggerModel? trigger,
  ) {
    final idx = _profiles.indexWhere((p) => p.id == profileId);
    if (idx == -1) return null;

    final c = _profiles[idx];
    final updated = ControllerProfileModel(
      id: c.id,
      name: c.name,
      schemaVersion: c.schemaVersion,
      rightStickMode: c.rightStickMode,
      mouseSensitivity: c.mouseSensitivity,
      isHidHideEnabled: c.isHidHideEnabled,
      quickSwitchKey: c.quickSwitchKey,
      bindings: c.bindings,
      isPrecisionModeEnabled: c.isPrecisionModeEnabled,
      precisionTriggerKey: c.precisionTriggerKey,
      precisionSensitivity: c.precisionSensitivity,
      sequences: c.sequences,
      entryTrigger: trigger,
    );

    _profiles[idx] = updated;
    return updated;
  }



  /// Elimina solo en memoria. 
  /// Devuelve el nuevo perfil activo si se borró el actual o el último.
  ControllerProfileModel? delete(String profileId) {
    _profiles = _profiles.where((p) => p.id != profileId).toList();
    if (_profiles.isEmpty) {
      final fallback = ControllerProfileModel(
        id: _uuid.v4(),
        name: 'Perfil Nuevo',
        bindings: const [],
      );
      _profiles = [fallback];
      return fallback;
    }
    return profileId == _activeProfileId ? _profiles.first : null;
  }



  /// Importa un bundle de perfiles desde un archivo.
  Future<ControllerProfileModel?> importBundle(String filePath) async {
    final loaded = await _storage.loadBundleFromFile(filePath);
    if (loaded.isEmpty) return null;
    _loadedBundlePath = filePath;
    _profiles = loaded;
    return _profiles.first;
  }



  /// Exporta un bundle de perfiles seleccionados a un archivo.
  Future<void> exportBundle(
    List<ControllerProfileModel> selected,
    String destinationPath,
  ) async {
    if (selected.isEmpty) return;
    await _storage.saveBundleToFile(destinationPath, selected);
  }
}