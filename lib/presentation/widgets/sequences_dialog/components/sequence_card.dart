
import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/data/models/button_sequence_model.dart';

import '../helpers/sequence_copy.dart';
import 'sequence_button_dropdown.dart';
import 'sequence_keys_list.dart';
import 'sequence_key_input.dart';

class SequenceCard extends StatelessWidget {
  const SequenceCard({
    super.key,
    required this.index,
    required this.sequence,
    required this.buttonOptions,
    required this.keyController,
    required this.onUpdate,
    required this.onDelete,
    required this.onAddKey,
  });

  final int index;
  final ButtonSequenceModel sequence;
  final List<String> buttonOptions;
  final TextEditingController keyController;

  final ValueChanged<ButtonSequenceModel> onUpdate;
  final VoidCallback onDelete;
  final ValueChanged<String> onAddKey;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    void update({
      String? nextButton,
      String? prevButton,
      List<String>? keys,
    }) {
      onUpdate(
        copySequence(
          sequence,
          nextButton: nextButton,
          prevButton: prevButton,
          keys: keys,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: 0.45,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  sequence.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${sequence.keys.length} teclas',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Eliminar secuencia',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: colors.error,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Buttons
          Row(
            children: [
              Expanded(
                child: SequenceButtonDropdown(
                  label: 'ANTERIOR',
                  value: sequence.prevButton,
                  options: buttonOptions,
                  onChanged: (value) {
                    update(prevButton: value);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SequenceButtonDropdown(
                  label: 'SIGUIENTE',
                  value: sequence.nextButton,
                  options: buttonOptions,
                  onChanged: (value) {
                    update(nextButton: value);
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Keys header
          Row(
            children: [
              Icon(
                Icons.drag_indicator,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                'ORDEN DE TECLAS',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Keys
          SequenceKeysList(
            sequenceId: sequence.id,
            keys: sequence.keys,
            onReorder: (keys) {
              update(keys: keys);
            },
            onRemove: (keyIndex) {
              final keys = List<String>.from(sequence.keys)
                ..removeAt(keyIndex);

              update(keys: keys);
            },
          ),

          const SizedBox(height: 12),

          // Input
          SequenceKeyInput(
            controller: keyController,
            onAdd: onAddKey,
          ),
        ],
      ),
    );
  }
}
