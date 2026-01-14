// ignore_for_file: avoid_dynamic_calls
import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';

import '../viewmodels/parcours_interface.dart';

class Parcours extends Equatable implements ParcoursInterface {
  const Parcours({
    required this.id,
    required this.duree,
    required this.titre,
    required this.description,
    required this.descriptionCourte,
    required this.image,
    required this.oeuvres,
    required this.idParcoursSuggere,
    this.cadrePhoto,
  });

  factory Parcours.fromJSON(final Map<String, dynamic> json) {
    try {
      final Parcours parcours = Parcours(
        id: json['id'] as String,
        duree: json['duree'] as String,
        titre: json['titre'] as String,
        description: json['description'] as String,
        descriptionCourte: json['descriptionCourte'] as String,
        image: (json['imagePrincipale'] as Map<String, dynamic>)['url']
            .split('/')
            .last as String,
        oeuvres: List<Map<String, dynamic>>.from(
          json['oeuvres'] as Iterable<dynamic>,
        ).map(OeuvreParcours.fromJSON).toList()
          ..sort(
            (final OeuvreParcours a, final OeuvreParcours b) =>
                a.position.compareTo(b.position),
          ),
        idParcoursSuggere: json['parcoursSuggere'] as String,
      );
      return parcours;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  String get idUnique => id;

  @override
  List<OeuvreParcours> get listeOeuvres => oeuvres;

  @override
  String get imageParcours => image;

  @override
  String get idSuggere => idParcoursSuggere;

  @override
  int get dureeParcours => int.parse(duree);

  @override
  bool get isScenarise => false;

  @override
  String? get cadrePhotoParcours => cadrePhoto;

  final String id;
  final String duree;
  final String titre;
  final String description;
  final String descriptionCourte;
  final String image;
  final List<OeuvreParcours> oeuvres;
  final String idParcoursSuggere;
  final String? cadrePhoto;

  @override
  List<Object?> get props => <Object?>[
        id,
        duree,
        titre,
        description,
        image,
        oeuvres,
        idParcoursSuggere,
        cadrePhoto,
      ];
}
