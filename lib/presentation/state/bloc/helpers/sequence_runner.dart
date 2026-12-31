
import 'package:pad_bind/data/models/button_sequence_model.dart';

class SequenceRunner {

  final Map<String, int> _currentIndex = {};

  void resetAll() => _currentIndex.clear();

  /// Si algún botón recién presionado mapea directamente a una tecla de la secuencia
  /// (por ejemplo cruceta -> '3'), sincroniza el índice actual a esa posición.
  void syncIndicesFromTargets({
    required List<ButtonSequenceModel> sequences,
    required Set<String> newlyPressedTargets,
  }) {
    if (newlyPressedTargets.isEmpty) return;

    for (final seq in sequences) {
      if (seq.keys.isEmpty) continue;
      for (final target in newlyPressedTargets) {
        final idx = seq.keys.indexOf(target.toLowerCase());
        if (idx >= 0) {
          _currentIndex[seq.id] = idx;
          break;
        }
      }
    }
  }

  /// Evalúa los botones recién presionados contra las secuencias del perfil.
  ({List<String> keysToTap, Set<String> consumedButtons}) process({
    required List<ButtonSequenceModel> sequences,
    required Set<String> newlyPressedButtons,
  }) {
    final keysToTap = <String>[];
    final consumedButtons = <String>{};

    for (final seq in sequences) {
      if (seq.keys.isEmpty) continue;
      final nextBtn = seq.nextButton.trim().toLowerCase();
      final prevBtn = seq.prevButton.trim().toLowerCase();
      var idx = _currentIndex[seq.id] ?? 0;

      if (nextBtn.isNotEmpty && newlyPressedButtons.contains(nextBtn)) {
        idx = (idx + 1) % seq.keys.length;
        _currentIndex[seq.id] = idx;
        keysToTap.add(seq.keys[idx]);
        consumedButtons.add(nextBtn);
      } else if (prevBtn.isNotEmpty && newlyPressedButtons.contains(prevBtn)) {
        idx = (idx - 1 + seq.keys.length) % seq.keys.length;
        _currentIndex[seq.id] = idx;
        keysToTap.add(seq.keys[idx]);
        consumedButtons.add(prevBtn);
      }
    }

    return (keysToTap: keysToTap, consumedButtons: consumedButtons);
  }
}