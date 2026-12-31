
import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/data/models/button_sequence_model.dart';
import 'package:uuid/uuid.dart';

import 'components/sequence_card.dart';
import 'components/sequence_empty_state.dart';
import 'helpers/sequence_copy.dart';

class SequencesDialog extends StatefulWidget {
  const SequencesDialog({
    super.key,
    required this.initialSequences,
  });

  final List<ButtonSequenceModel> initialSequences;

  static Future<List<ButtonSequenceModel>?> show(
    BuildContext context,
    List<ButtonSequenceModel> sequences,
  ) {
    return showDialog<List<ButtonSequenceModel>>(
      context: context,
      builder: (_) => SequencesDialog(
        initialSequences: sequences,
      ),
    );
  }

  @override
  State<SequencesDialog> createState() =>
      _SequencesDialogState();
}

class _SequencesDialogState extends State<SequencesDialog> {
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

  late List<ButtonSequenceModel> _items;

  final _keyController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _items = List<ButtonSequenceModel>.from(
      widget.initialSequences,
    );
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }



  /// Agrega una nueva secuencia a la lista de secuencias.
  void _addSequence() {
    setState(() {
      _items.add(
        ButtonSequenceModel(
          id: _uuid.v4(),
          name: 'Secuencia ${_items.length + 1}',
          nextButton: 'right_shoulder',
          prevButton: 'left_shoulder',
          keys: const ['1', '2', '3', '4'],
        ),
      );
    });
  }



  /// Actualiza una secuencia existente en la lista de secuencias.
  void _updateSequence(
    int index,
    ButtonSequenceModel updated,
  ) {
    setState(() {
      _items[index] = updated;
    });
  }



  /// Elimina una secuencia de la lista de secuencias.
  void _deleteSequence(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }



  /// Agrega una nueva tecla a una secuencia existente.
  void _appendKey(
    int index,
    ButtonSequenceModel sequence,
    String raw,
  ) {
    final cleaned = raw.trim().toLowerCase();

    if (cleaned.isEmpty) return;

    _keyController.clear();

    _updateSequence(
      index,
      copySequence(
        sequence,
        keys: [...sequence.keys, cleaned],
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colors.outlineVariant.withValues(
            alpha: 0.35,
          ),
        ),
      ),
      titlePadding: const EdgeInsets.fromLTRB(
        24, 24, 24, 12,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        24, 8, 24, 16,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        24, 8, 24, 20,
      ),

      //: Header
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.primary.withValues(
                alpha: 0.12,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.keyboard_alt_outlined,
              color: colors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Secuencias cíclicas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Configura las teclas y controles',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          IconButton.filledTonal(
            tooltip: 'Agregar secuencia',
            onPressed: _addSequence,
            icon: const Icon(Icons.add),
          ),
        ],
      ),

      //: Content
      content: SizedBox(
        width: 550,
        height: 470,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            //: Sequences header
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_items.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            //: Sequences list
            Expanded(
              child: _items.isEmpty
                  ? SequenceEmptyState(
                      onCreate: _addSequence,
                    )
                  : ListView.separated(
                      itemCount: _items.length,
                      padding: const EdgeInsets.only(
                        bottom: 4,
                      ),
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final sequence = _items[index];

                        return SequenceCard(
                          key: ValueKey(sequence.id),
                          index: index,
                          sequence: sequence,
                          buttonOptions: _buttonOptions,
                          keyController: _keyController,
                          onUpdate: (updated) => _updateSequence(index, updated),
                          onDelete: () => _deleteSequence(index),
                          onAddKey: (value) => _appendKey(index, sequence, value),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      //: Actions
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(_items),
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Guardar cambios'),
        ),
      ],
    );
  }
}
