
import 'package:material_ui/material_ui.dart';

class SequenceEmptyState extends StatelessWidget {
  const SequenceEmptyState({
    super.key,
    required this.onCreate,
  });

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.playlist_add_outlined,
            size: 48,
            color: colors.onSurfaceVariant.withValues(
              alpha: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No hay secuencias configuradas',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega una para comenzar',
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Crear secuencia'),
          ),
        ],
      ),
    );
  }
}
