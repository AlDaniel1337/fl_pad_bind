import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/data/models/controller_profile_model.dart';
import 'package:pad_bind/data/models/entry_trigger_model.dart';

class EntryTriggerTab extends StatefulWidget {
  const EntryTriggerTab({
    super.key,
    required this.profiles,
    required this.activeProfileId,
    required this.onEntryTriggerChanged,
  });

  final List<ControllerProfileModel> profiles;
  final String activeProfileId;
  final void Function(String profileId, EntryTriggerModel? trigger)
      onEntryTriggerChanged;

  @override
  State<EntryTriggerTab> createState() => _EntryTriggerTabState();
}

class _EntryTriggerTabState extends State<EntryTriggerTab> {
  static const _targetOptions = [
    'mouse_left',
    'mouse_right',
    'mouse_middle',
    'space',
    'shift',
    'ctrl',
    'alt',
    'e',
    'q',
    'f',
  ];

  String? _conflictError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Caso 1: No hay perfiles cargados
    if (widget.profiles.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.folder_off_outlined,
              size: 40,
              color: colors.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              'No hay perfiles cargados',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Carga o crea un perfil para configurar el acceso rápido.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    // Caso 2: Solo hay 1 perfil
    if (widget.profiles.length < 2) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.looks_one_outlined,
              size: 40,
              color: colors.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Text(
              'Necesitas al menos 2 perfiles',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'El acceso rápido por repetición sirve para cambiar\nentre perfiles distintos.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final active = widget.profiles
            .where((p) => p.id == widget.activeProfileId)
            .firstOrNull ??
        widget.profiles.first;

    final rule = active.entryTrigger ?? const EntryTriggerModel();

    void tryUpdate(EntryTriggerModel next) {
      final conflict = next.isEnabled
          ? widget.profiles.where((p) => p.id != active.id).where((p) {
              final r = p.entryTrigger;
              return r != null &&
                  r.isEnabled &&
                  r.targetKey == next.targetKey &&
                  r.requiredCount == next.requiredCount;
            }).firstOrNull
          : null;

      if (conflict != null) {
        setState(() {
          _conflictError =
              'Ya usada por "${conflict.name}" (${next.targetKey} × ${next.requiredCount}).';
        });
        return;
      }

      setState(() => _conflictError = null);
      widget.onEntryTriggerChanged(active.id, next);
    }

    return ListView(
      children: [
        // Material evita el assertion de ListTile dentro de DecoratedBox con color
        Material(
          color: colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Acceso rápido para "${active.name}"',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Si ya estás en este perfil, los toques se ignoran.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  value: rule.isEnabled,
                  onChanged: (v) => tryUpdate(
                    EntryTriggerModel(
                      isEnabled: v,
                      targetKey: rule.targetKey,
                      requiredCount: rule.requiredCount,
                      windowMs: rule.windowMs,
                    ),
                  ),
                ),
                if (_conflictError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _conflictError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _targetOptions.contains(rule.targetKey)
                      ? rule.targetKey
                      : _targetOptions.first,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: 'Tecla o clic',
                    filled: true,
                    fillColor: colors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: _targetOptions
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    tryUpdate(
                      EntryTriggerModel(
                        isEnabled: rule.isEnabled,
                        targetKey: v,
                        requiredCount: rule.requiredCount,
                        windowMs: rule.windowMs,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child:
                          Text('Repeticiones continuas: ${rule.requiredCount}'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: rule.requiredCount > 2
                          ? () => tryUpdate(
                                EntryTriggerModel(
                                  isEnabled: rule.isEnabled,
                                  targetKey: rule.targetKey,
                                  requiredCount: rule.requiredCount - 1,
                                  windowMs: rule.windowMs,
                                ),
                              )
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: rule.requiredCount < 6
                          ? () => tryUpdate(
                                EntryTriggerModel(
                                  isEnabled: rule.isEnabled,
                                  targetKey: rule.targetKey,
                                  requiredCount: rule.requiredCount + 1,
                                  windowMs: rule.windowMs,
                                ),
                              )
                          : null,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text('Margen: ${rule.windowMs} ms'),
                    Expanded(
                      child: Slider(
                        value: rule.windowMs.clamp(200, 1500).toDouble(),
                        min: 200,
                        max: 1500,
                        divisions: 13,
                        label: '${rule.windowMs} ms',
                        onChanged: (v) => tryUpdate(
                          EntryTriggerModel(
                            isEnabled: rule.isEnabled,
                            targetKey: rule.targetKey,
                            requiredCount: rule.requiredCount,
                            windowMs: v.round(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}