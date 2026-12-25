import 'package:material_ui/material_ui.dart';

class CaptureBanner extends StatelessWidget {

  final String text;
  final VoidCallback onCancelBind;

  const CaptureBanner({
    super.key, 
    required this.text, 
    required this.onCancelBind
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          TextButton(
            onPressed: onCancelBind,
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }
}