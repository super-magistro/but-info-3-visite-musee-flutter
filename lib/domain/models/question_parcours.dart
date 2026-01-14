import 'package:visite_musee/domain/models/dialogue_oeuvre.dart';
import 'package:visite_musee/domain/models/enigme_finale.dart';
import 'package:visite_musee/domain/models/response.dart';

class QuestionParcours {
  final EnigmeFinal enigmeFinal;
  final DialogueOeuvre dialoguesParOeuvre;

  QuestionParcours({
    required this.enigmeFinal,
    required this.dialoguesParOeuvre,
  });

  factory QuestionParcours.fromJson(Map<String, dynamic> json) {
    return QuestionParcours(
        enigmeFinal: json['enigme_finale'].map(EnigmeFinal.fromJson),
        dialoguesParOeuvre: json['dialogues_par_oeuvre'].map(EnigmeFinal.fromJson),
    );
  }
}
