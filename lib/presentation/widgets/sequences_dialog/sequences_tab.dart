import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/data/models/button_sequence_model.dart';
import 'package:uuid/uuid.dart';

import 'components/sequence_card.dart';
import 'components/sequence_empty_state.dart';
import 'helpers/sequence_copy.dart';

class SequencesTab extends StatefulWidget {
  const SequencesTab({
    super.key,
    required this.sequences,
    required this.onChanged,
  });

  final List<ButtonSequenceModel> sequences;
  final ValueChanged<List<ButtonSequenceModel>> onChanged;

  @override
  State<SequencesTab> createState() => _SequencesTabState();
}

class _SequencesTabState extends State<SequencesTab> {
  static const _uuid = Uuid();
  static const _buttonOptions = [
    'left_shoulder',
    'right_shoulder',
    'left_trigger',
    'right_trigger',
    'south',
    'east',
    'west',
    'north',
    'dpup',
    'dpdown',
    'dpleft',
    'dpright',
  ];

  final _keyController = TextEditingController();

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  void _addSequence() {
    widget.onChanged([
      ...widget.sequences,
      ButtonSequenceModel(
        id: _uuid.v4(),
        name: 'Secuencia ${widget.sequences.length + 1}',
        nextButton: 'right_shoulder',
        prevButton: 'left_shoulder',
        keys: const ['1', '2', '3', '4'],
      ),
    ]);
  }

  void _updateSequence(int index, ButtonSequenceModel updated) {
    final next = List<ButtonSequenceModel>.from(widget.sequences);
    next[index] = updated;
    widget.onChanged(next);
  }

  void _deleteSequence(int index) {
    final next = List<ButtonSequenceModel>.from(widget.sequences)
      ..removeAt(index);
    widget.onChanged(next);
  }

  void _appendKey(int index, ButtonSequenceModel sequence, String raw) {
    final cleaned = raw.trim().toLowerCase();
    if (cleaned.isEmpty) return;
    _keyController.clear();
    _updateSequence(
      index,
      copySequence(sequence, keys: [...sequence.keys, cleaned]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = widget.sequences;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'SECUENCIAS',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${items.length}',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            IconButton.filledTonal(
              visualDensity: VisualDensity.compact,
              tooltip: 'Agregar secuencia',
              onPressed: _addSequence,
              icon: const Icon(Icons.add, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: items.isEmpty
              ? SequenceEmptyState(onCreate: _addSequence)
              : ListView.separated(
                  itemCount: items.length,
                  padding: const EdgeInsets.only(bottom: 4),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final sequence = items[index];
                    return SequenceCard(
                      key: ValueKey(sequence.id),
                      index: index,
                      sequence: sequence,
                      buttonOptions: _buttonOptions,
                      onUpdate: (updated) => _updateSequence(index, updated),
                      onDelete: () => _deleteSequence(index),
                      onAddKey: (value) => _appendKey(index, sequence, value),
                    );
                  },
                ),
        ),
      ],
    );
  }
}