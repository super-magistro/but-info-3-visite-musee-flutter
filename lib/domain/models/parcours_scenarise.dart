import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/question_parcours.dart';

import '../viewmodels/parcours_interface.dart';
import 'oeuvre_parcours.dart';

class ParcoursScenarise extends Equatable implements ParcoursInterface {
  final String id;
  final String titre;
  final String descriptionCourte;
  final String? descriptionLongue;
  final String image;
  final List<String> tags;
  final int duree;
  final List<OeuvreParcours> oe;
  final String? cadrePhoto;
  final QuestionParcours questions;
  final double? notation;
  final int? nbNotation;
  final int? temps;

  const ParcoursScenarise({
    required this.id,
    required this.titre,
    required this.descriptionCourte,
    required this.descriptionLongue,
    required this.image,
    required this.tags,
    required this.duree,
    required this.oe,
    required this.cadrePhoto,
    required this.questions,
    this.notation,
    this.nbNotation,
    this.temps,
  });

  ParcoursScenarise copyWith({
    double? notation,
    int? nbNotation,
    int? temps,
  }) {
    return ParcoursScenarise(
      id: id,
      titre: titre,
      descriptionCourte: descriptionCourte,
      descriptionLongue: descriptionLongue,
      image: image,
      tags: tags,
      duree: duree,
      oe: oe,
      cadrePhoto: cadrePhoto,
      questions: questions,
      notation: notation ?? this.notation,
      nbNotation: nbNotation ?? this.nbNotation,
      temps: temps ?? this.temps,
    );
  }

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
        duree: int.tryParse(json['duree']?.toString() ?? '0') ?? 0,
        questions: QuestionParcours.fromJson(
            json['questions'] as Map<String, dynamic>),
        oe: List<Map<String, dynamic>>.from(
          json['oeuvres'] as Iterable<dynamic>,
        ).map(OeuvreParcours.fromJSON).toList()
          ..sort(
            (final OeuvreParcours a, final OeuvreParcours b) =>
                a.position.compareTo(b.position),
          ),
        cadrePhoto: json['cadrePhoto'] as String?,
      );
      return parcoursScenarise;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  String get idUnique => id;

  @override
  List<OeuvreParcours> get listeOeuvres => oe;

  @override
  String? get cadrePhotoParcours => cadrePhoto;

  @override
  String get imageParcours => image;

  @override
  String? get idSuggere => null;

  @override
  int get dureeParcours => duree;

  @override
  bool get isScenarise => true;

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
        cadrePhoto,
        questions,
        notation,
        nbNotation,
        temps,
      ];
}
