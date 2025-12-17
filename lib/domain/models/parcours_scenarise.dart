import 'package:equatable/equatable.dart';

class ParcoursScenarise extends Equatable {
  final int id;
  final String titre;
  final String descriptionCourte;
  final String? descriptionLongue;
  final int image;
  final List<String> tags;
  final int premiereEtape;
  final int duree;

  const ParcoursScenarise({
    required this.id,
    required this.titre,
    required this.descriptionCourte,
    required this.descriptionLongue,
    required this.image,
    required this.tags,
    required this.premiereEtape,
    required this.duree,
  });

  factory ParcoursScenarise.fromJSON(final Map<String, dynamic> json) {
    try {
      final ParcoursScenarise parcoursScenarise = ParcoursScenarise(
        id: json['id'] as int,
        titre: json['titre'] as String,
        descriptionCourte: json['descriptionCourte'] as String,
        descriptionLongue: json['descriptionLongue'] as String?,
        image: json['image'] as int,
        tags: List<String>.from(json['tags'] as Iterable<dynamic>),
        premiereEtape: json['premiereEtape'] as int,
        duree: json['duree'] as int,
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
        premiereEtape,
        duree,
      ];
}
