import 'package:visite_musee/domain/models/enigme_finale.dart';
import 'package:visite_musee/domain/models/quizz.dart';
import 'package:visite_musee/domain/models/response.dart';

class DialogueOeuvre {
  final int idOeuvre;
  final String messages_introduction;
  final List<Quiz> quiz;

  DialogueOeuvre({
    required this.idOeuvre,
    required this.messages_introduction,
    required this.quiz,
  });

  factory DialogueOeuvre.fromJson(Map<String, dynamic> json) {
    return DialogueOeuvre(
        idOeuvre: json['idOeuvre'],
        messages_introduction: json['messages_introduction'],
        quiz: List<Map<String, dynamic>>.from(
          json['quiz'] as Iterable<dynamic>,
        ).map(Quiz.fromJson).toList(),
    );
  }
}
