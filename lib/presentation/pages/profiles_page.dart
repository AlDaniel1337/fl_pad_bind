import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/presentation/widgets/confirm_action_dialog.dart';
import 'package:pad_bind/presentation/widgets/export_profiles_dialog.dart';
import '../../data/models/controller_profile_model.dart';

typedef CustomCallback = void Function(
  ControllerProfileModel 
  profile, 
  String value
);

typedef ExportBundleCallback = void Function(
  List<ControllerProfileModel> selected,
  String destinationPath,
);

class ProfilesPage extends StatelessWidget {
  const ProfilesPage({
    super.key,
    required this.profiles,
    required this.activeProfileId,
    required this.onSelectProfile,
    required this.onCreateProfile,
    required this.onDeleteProfile,
    required this.onImportProfile,
    required this.onExportBundle,
    required this.onDuplicateProfile,
    required this.onChangeProfileQuickKey,
    required this.onRenameProfile,
  });

  final List<ControllerProfileModel> profiles;
  final String activeProfileId;
  final ValueChanged<ControllerProfileModel> onSelectProfile;
  final ValueChanged<String> onCreateProfile;
  final ValueChanged<ControllerProfileModel> onDeleteProfile;
  final ValueChanged<String> onImportProfile;
  final ExportBundleCallback onExportBundle;
  final CustomCallback onDuplicateProfile;
  final CustomCallback onChangeProfileQuickKey;
  final CustomCallback onRenameProfile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfiles de PadBind'),
        actions: [
          IconButton(
            tooltip: 'Importar JSON',
            icon: const Icon(Icons.file_open_outlined),
            onPressed: () => _handleImport(context),
          ),
          IconButton(
            tooltip: 'Nuevo perfil',
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateDialog(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: profiles.isEmpty
          ? const Center(
              child: Text('No hay perfiles guardados aún. Crea o importa uno.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: profiles.length,
              itemBuilder: (context, index) {
                final profile = profiles[index];
                final isActive = profile.id == activeProfileId;

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: isActive
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outlineVariant,
                      width: isActive ? 1.5 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(
                      isActive ? Icons.check_circle : Icons.sports_esports_outlined,
                      color: isActive
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(
                      profile.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${profile.bindings.length} mapeos • '
                      'R-Stick: ${profile.rightStickMode.name}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    onTap: () {
                      onSelectProfile(profile);
                      Navigator.of(context).pop();
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Tooltip(
                          message: 'Tecla de acceso rápido',
                          child: SizedBox(
                            width: 70,
                            child: TextField(
                              controller: TextEditingController(text: profile.quickSwitchKey),
                              textAlign: TextAlign.center,
                              maxLength: 1,
                              decoration: const InputDecoration(
                                counterText: '',
                                isDense: true,
                                labelText: 'Tecla',
                                border: OutlineInputBorder(),
                              ),
                              onSubmitted: (val) => onChangeProfileQuickKey(profile, val),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Renombrar perfil',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showRenameDialog(context, profile),
                        ),
                        IconButton(
                          tooltip: 'Duplicar perfil',
                          icon: const Icon(Icons.copy_outlined, size: 20),
                          onPressed: () => _showDuplicateDialog(context, profile),
                        ),
                        IconButton(
                          tooltip: 'Exportar perfiles seleccionados',
                          icon: const Icon(Icons.file_upload_outlined),
                          onPressed: profiles.isEmpty ? null : () => _handleExportBundle(context),
                        ),
                        IconButton(
                          tooltip: 'Eliminar perfil',
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          onPressed: () async {
                            final ok = await showConfirmActionDialog(
                              context,
                              title: 'Eliminar perfil',
                              message: '¿Eliminar permanentemente "${profile.name}"?',
                              confirmLabel: 'Eliminar',
                              isDestructive: true,
                            );
                            if (ok) onDeleteProfile(profile);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo perfil'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nombre del juego o perfil',
            hintText: 'Ej. Hollow Knight',
          ),
          onSubmitted: (value) => Navigator.of(ctx).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Crear'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      onCreateProfile(name);
    }
  }

  Future<void> _handleImport(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final path = result?.files.single.path;
    if (path != null) {
      onImportProfile(path);
    }
  }

  Future<void> _handleExportBundle(BuildContext context) async {
    final selected = await ExportProfilesDialog.show(context, profiles);
    if (selected == null || selected.isEmpty) return;

    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Guardar paquete de perfiles',
      fileName: 'padbind_perfiles.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (path != null) {
      final finalPath =
          path.toLowerCase().endsWith('.json') ? path : '$path.json';
      onExportBundle(selected, finalPath);
    }
}

  Future<void> _showDuplicateDialog(
    BuildContext context,
    ControllerProfileModel source,
  ) async {
    final controller = TextEditingController(text: '${source.name} (Copia)');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Duplicar perfil'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nuevo nombre'),
          onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Duplicar'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      onDuplicateProfile(source, name);
    }
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    ControllerProfileModel profile,
  ) async {
    final controller = TextEditingController(text: profile.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Renombrar perfil'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nuevo nombre'),
          onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Renombrar'),
          ),
        ],
      ),
    );

    if (newName != null &&
        newName.isNotEmpty &&
        newName != profile.name) {
      onRenameProfile(profile, newName);
    }
  }
}