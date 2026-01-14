import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/question_parcours.dart';

import 'oeuvre_parcours.dart';

class ParcoursScenarise extends Equatable {
  final String id;
  final String titre;
  final String descriptionCourte;
  final String? descriptionLongue;
  final String image;
  final List<String> tags;
  final String duree;
  final List<OeuvreParcours> oe;
  final QuestionParcours questions;

  const ParcoursScenarise({
    required this.id,
    required this.titre,
    required this.descriptionCourte,
    required this.descriptionLongue,
    required this.image,
    required this.tags,
    required this.duree,
    required this.oe,
    required this.questions,
  });

  factory ParcoursScenarise.fromJSON(final Map<String, dynamic> json) {
    try {
      final ParcoursScenarise parcoursScenarise = ParcoursScenarise(
        id: json['id'] as String,
        titre: json['titre'] as String,
        descriptionCourte: json['descriptionCourte'] as String,
        descriptionLongue: json['description'] as String?,
        image: (json['imagePrincipale'] as Map<String, dynamic>)['url']
            .split('/')
            .last as String,
        tags: List<String>.from(json['tags'] as Iterable<dynamic>),
        duree: json['duree'] as String,
        questions: QuestionParcours.fromJson(json['questions'] as Map<String, dynamic>),
        oe: List<Map<String, dynamic>>.from(
          json['oeuvres'] as Iterable<dynamic>,
        ).map(OeuvreParcours.fromJSON).toList()
          ..sort(
            (final OeuvreParcours a, final OeuvreParcours b) =>
                a.position.compareTo(b.position),
          ),
      );
      return parcoursScenarise;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        titre,
        descriptionCourte,
        descriptionLongue,
        image,
        tags,
        duree,
        oe,
      ];
}
