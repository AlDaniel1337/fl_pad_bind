
import 'package:pad_bind/data/models/button_sequence_model.dart';

ButtonSequenceModel copySequence(
  ButtonSequenceModel seq, {
  String? name,
  String? nextButton,
  String? prevButton,
  List<String>? keys,
}) {
  return ButtonSequenceModel(
    id: seq.id,
    name: name ?? seq.name,
    nextButton: nextButton ?? seq.nextButton,
    prevButton: prevButton ?? seq.prevButton,
    keys: keys ?? seq.keys,
  );
}
