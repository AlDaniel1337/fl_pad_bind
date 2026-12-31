
import 'package:material_ui/material_ui.dart';

class SequenceKeyTile extends StatelessWidget {
  const SequenceKeyTile({
    super.key,
    required this.value,
    required this.onRemove,
  });

  final String value;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      
      margin: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),

      child: ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        leading: Icon(
          Icons.drag_handle,
          size: 18,
          color: colors.onSurfaceVariant,
        ),
        title: Text(
          value.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        trailing: IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Eliminar tecla',
          icon: Icon(
            Icons.close,
            size: 16,
            color: colors.onSurfaceVariant,
          ),
          onPressed: onRemove,
        ),
      ),
    );
  }
}
