import 'package:visite_musee/domain/models/enigme_finale.dart';
import 'dialogue.dart';

class QuestionParcours {
  final EnigmeFinal enigmeFinal;
  final Map<String, ScenarioDialogue> dialoguesParOeuvre;

  QuestionParcours({
    required this.enigmeFinal,
    required this.dialoguesParOeuvre,
  });

  factory QuestionParcours.fromJson(Map<String, dynamic> json) {
    return QuestionParcours(
      enigmeFinal: EnigmeFinal.fromJson(json['enigme_finale'] as Map<String, dynamic>),
      dialoguesParOeuvre:
          (json['dialogues_par_oeuvre'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, ScenarioDialogue.fromJson(value)),
      ),
    );
  }
}
