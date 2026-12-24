import 'package:material_ui/material_ui.dart';
import '../contracts/mapper_view_model.dart';

class ModeSwitcher extends StatelessWidget {
  const ModeSwitcher({
    super.key,
    required this.currentMode,
    required this.onChanged,
  });

  final AppViewMode currentMode;
  final ValueChanged<AppViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<AppViewMode>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(
          value: AppViewMode.compact,
          icon: Icon(Icons.view_agenda_outlined, size: 18),
          label: Text('Compacto'),
        ),
        ButtonSegment(
          value: AppViewMode.extended,
          icon: Icon(Icons.keyboard_outlined, size: 18),
          label: Text('Teclado'),
        ),
        ButtonSegment(
          value: AppViewMode.visualController,
          icon: Icon(Icons.gamepad_outlined, size: 18),
          label: Text('Mando'),
        ),
      ],
      selected: {currentMode},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}