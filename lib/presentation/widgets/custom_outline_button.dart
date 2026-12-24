import 'package:material_ui/material_ui.dart';

class CustomOutlineButton extends StatelessWidget {

  final bool isValueEnabled;
  final VoidCallback onPressed;
  final String label;
  final String? tooltipMessage;
   
  const CustomOutlineButton({
    super.key, 
    required this.isValueEnabled, 
    required this.onPressed,
    required this.label,
    this.tooltipMessage,
  });
  
  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltipMessage ?? '',
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: isValueEnabled ? Colors.green : Colors.grey,
          ),
        ),
        child: Text(label, 
          style: TextStyle(
            color: isValueEnabled 
              ? Colors.green 
              : Colors.grey
            )
        ),
      ),
    );
  }
}