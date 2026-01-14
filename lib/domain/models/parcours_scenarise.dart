import 'package:equatable/equatable.dart';

import '../viewmodels/parcours_interface.dart';
import 'oeuvre_parcours.dart';

class ParcoursScenarise extends Equatable implements ParcoursInterface {
  final int id;
  final String titre;
  final String descriptionCourte;
  final String? descriptionLongue;
  final String image;
  final List<String> tags;
  final int duree;
  final List<OeuvreParcours> oe;
  final String? cadrePhoto;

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
  });

  factory ParcoursScenarise.fromJSON(final Map<String, dynamic> json) {
    try {
      final ParcoursScenarise parcoursScenarise = ParcoursScenarise(
        id: json['id'] as int,
        titre: json['titre'] as String,
        descriptionCourte: json['descriptionCourte'] as String,
        descriptionLongue: json['descriptionLongue'] as String?,
        image: json['image']['url'] as String,
        tags: List<String>.from(json['tags'] as Iterable<dynamic>),
        duree: json['duree'] as int,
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
  String get idUnique => id.toString();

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
      ];
}
