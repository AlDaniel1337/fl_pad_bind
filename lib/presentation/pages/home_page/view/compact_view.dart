import 'package:material_ui/material_ui.dart';
import 'package:pad_bind/presentation/contracts/mapper_view_model.dart';
import 'package:pad_bind/presentation/widgets/binding_row.dart';
import 'package:pad_bind/presentation/widgets/confirm_action_dialog.dart';

class CompactView extends StatelessWidget {

  final VoidCallback onStartQuickBind;
  final void Function(String) onEditBinding;
  final void Function(String) onDeleteBinding;

  final List<BindingRowItem> bindings;

  const CompactView({
    super.key, 
    required this.bindings,
    required this.onStartQuickBind,
    required this.onEditBinding,
    required this.onDeleteBinding,
  });
  
  @override
  Widget build(BuildContext context) {
    
    final keyboardItems = bindings.where((b) => !b.isGamepadRemap).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [

        FilledButton.icon(
          onPressed: onStartQuickBind,
          icon: const Icon(Icons.add),
          label: const Text('Mapear tecla -> botón'),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: keyboardItems.isEmpty
            ? const Center(child: Text('Aún no hay teclas mapeadas.'))
            : ListView.builder(
                itemCount: keyboardItems.length,
                itemBuilder: (context, index) {
                  final item = keyboardItems[index];
                  
                  return BindingRow(
                    item: item,
                    onEdit: () => onEditBinding(item.id),
                    onDelete: () async {
                      final ok = await showConfirmActionDialog(
                        context,
                        title: 'Eliminar mapeo',
                        message: '¿Eliminar la asignación ${item.targetLabel} ↔ ${item.sourceLabel}?',
                        confirmLabel: 'Eliminar',
                        isDestructive: true,
                      );
                      if (ok) onDeleteBinding(item.id);
                    },
                  );
                },
              ),
        ),
      ],
    );
  }
}