import 'package:material_ui/material_ui.dart';
import '../contracts/mapper_view_model.dart';

class BindingRow extends StatelessWidget {
  const BindingRow({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final BindingRowItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [

            _KeyBadge(
              label: item.targetLabel,
              color: theme.colorScheme.primaryContainer,
              textColor: theme.colorScheme.onPrimaryContainer,
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(Icons.swap_horiz, size: 18),
            ),

            _KeyBadge(
              label: item.sourceLabel,
              color: theme.colorScheme.secondaryContainer,
              textColor: theme.colorScheme.onSecondaryContainer,
            ),
            const Spacer(),
            
            IconButton(
              tooltip: 'Modificar mapeo',
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: onEdit,
            ),

            IconButton(
              tooltip: 'Eliminar mapeo',
              icon: Icon(
                Icons.delete_outline,
                size: 18,
                color: theme.colorScheme.error,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyBadge extends StatelessWidget {
  const _KeyBadge({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}