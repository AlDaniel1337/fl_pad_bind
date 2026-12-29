import 'package:material_ui/material_ui.dart';
import '../../data/models/controller_profile_model.dart';

class ExportProfilesDialog extends StatefulWidget {
  const ExportProfilesDialog({super.key, required this.profiles});

  final List<ControllerProfileModel> profiles;

  static Future<List<ControllerProfileModel>?> show(
    BuildContext context,
    List<ControllerProfileModel> profiles,
  ) {
    return showDialog<List<ControllerProfileModel>>(
      context: context,
      builder: (_) => ExportProfilesDialog(profiles: profiles),
    );
  }

  @override
  State<ExportProfilesDialog> createState() => _ExportProfilesDialogState();
}

class _ExportProfilesDialogState extends State<ExportProfilesDialog> {
  late final Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = widget.profiles.map((p) => p.id).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final allSelected = _selectedIds.length == widget.profiles.length;

    return AlertDialog(
      title: const Text('Exportar perfiles'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CheckboxListTile(
              dense: true,
              title: const Text(
                'Seleccionar todos',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              value: allSelected,
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    _selectedIds.addAll(widget.profiles.map((p) => p.id));
                  } else {
                    _selectedIds.clear();
                  }
                });
              },
            ),
            const Divider(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.profiles.length,
                itemBuilder: (context, index) {
                  final p = widget.profiles[index];
                  return CheckboxListTile(
                    dense: true,
                    title: Text(p.name),
                    subtitle: Text('${p.bindings.length} mapeos'),
                    value: _selectedIds.contains(p.id),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedIds.add(p.id);
                        } else {
                          _selectedIds.remove(p.id);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _selectedIds.isEmpty
              ? null
              : () {
                  final selected = widget.profiles
                      .where((p) => _selectedIds.contains(p.id))
                      .toList();
                  Navigator.of(context).pop(selected);
                },
          child: Text('Exportar (${_selectedIds.length})'),
        ),
      ],
    );
  }
}