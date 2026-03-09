import 'package:visite_musee/domain/models/response.dart';


class Quiz {
  final String id;
  final String titre;
  final String question;
  final List<Reponse> reponses; // Relation 2...4

  Quiz({
    required this.id,
    required this.titre,
    required this.question,
    required this.reponses,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'],
      titre: json['titre'],
      question: json['question'],
      // On map les 2 à 4 réponses
      reponses: (json['reponses'] as List)
          .map((r) => Reponse.fromJson(r))
          .toList(),
    );
  }
}