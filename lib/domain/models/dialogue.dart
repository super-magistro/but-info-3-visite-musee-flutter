import 'package:visite_musee/domain/models/quizz.dart';

class ScenarioDialogue {
  final List<String> messagesIntroduction;
  final Quiz quiz;

  ScenarioDialogue({required this.messagesIntroduction, required this.quiz});

  factory ScenarioDialogue.fromJson(Map<String, dynamic> json) {
    try {
      return ScenarioDialogue(
        messagesIntroduction: List<String>.from(json['messages_introduction'] ?? []),
        // ⚠️ Vérifie que Quiz.fromJson accepte une Map simple sans ID
        quiz: Quiz.fromJson(json['quiz']),
      );
    } catch (e) {
      print("🔴 Erreur dans ScenarioDialogue.fromJson: $e");
      rethrow;
    }
  }
}