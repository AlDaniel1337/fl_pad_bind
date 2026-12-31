
import 'package:material_ui/material_ui.dart';

class SequenceKeyInput extends StatelessWidget {
  const SequenceKeyInput({
    super.key,
    required this.controller,
    required this.onAdd,
  });

  final TextEditingController controller;
  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    void submit() => onAdd(controller.text);

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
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
                  color: colors.outlineVariant.withValues(
                    alpha: 0.4,
                  ),
                ),
              ),
            ),
            onSubmitted: (_) => submit(),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Agregar tecla',
          onPressed: submit,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
