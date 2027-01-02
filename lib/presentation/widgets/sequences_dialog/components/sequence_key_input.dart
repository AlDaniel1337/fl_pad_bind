import 'package:material_ui/material_ui.dart';

class SequenceKeyInput extends StatefulWidget {
  const SequenceKeyInput({
    super.key,
    required this.onAdd,
  });

  final ValueChanged<String> onAdd;

  @override
  State<SequenceKeyInput> createState() => _SequenceKeyInputState();
}

class _SequenceKeyInputState extends State<SequenceKeyInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    widget.onAdd(value);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            style: theme.textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Nueva tecla (ej. 5, e, q)',
              prefixIcon: const Icon(
                Icons.keyboard,
                size: 18,
              ),
              isDense: true,
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Agregar tecla',
          onPressed: _submit,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}