
import 'package:material_ui/material_ui.dart';
import 'sequence_key_tile.dart';

class SequenceKeysList extends StatelessWidget {
  const SequenceKeysList({
    super.key,
    required this.sequenceId,
    required this.keys,
    required this.onReorder,
    required this.onRemove,
  });

  final String sequenceId;
  final List<String> keys;
  final ValueChanged<List<String>> onReorder;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    const double heightPerItem = 53;
    final double height = (keys.length * heightPerItem) >= 185 
      ? 185 
      : (keys.length * heightPerItem) - (keys.length);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: 0.3,
          ),
        ),
      ),
      child: keys.isEmpty
        ? Center(
            child: Text(
              'Agrega teclas para crear la secuencia',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          )
        : ReorderableListView.builder(
            padding: const EdgeInsets.symmetric(
              vertical: 4,
            ),
            itemCount: keys.length,
            onReorderItem: (oldIndex, newIndex) {
              final nextKeys = List<String>.from(keys);
              final item = nextKeys.removeAt(oldIndex);
              nextKeys.insert(newIndex, item);

              onReorder(nextKeys);
            },
            itemBuilder: (context, index) {
              return SequenceKeyTile(
                key: ValueKey(
                  '${sequenceId}_${index}_${keys[index]}',
                ),
                value: keys[index],
                onRemove: () => onRemove(index),
              );
            },
          ),
    );
  }
}
