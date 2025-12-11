import 'package:equatable/equatable.dart';

class ParcoursScenarise extends Equatable {
  final int id;
  final String titre;
  final String descriptionCourte;
  final String? descriptionLongue;
  final String image;
  final List<String> tags;
  final int premiereEtape;

  const ParcoursScenarise({
    required this.id,
    required this.titre,
    required this.descriptionCourte,
    required this.descriptionLongue,
    required this.image,
    required this.tags,
    required this.premiereEtape,
  });

  factory ParcoursScenarise.fromJSON(final Map<String, dynamic> json) {
    try {
      final ParcoursScenarise parcoursScenarise = ParcoursScenarise(
        id: json['id'] as int,
        titre: json['titre'] as String,
        descriptionCourte: json['descriptionCourte'] as String,
        descriptionLongue: json['descriptionLongue'] as String?,
        image: json['image'] as String,
        tags: List<String>.from(json['tags'] as Iterable<dynamic>),
        premiereEtape: json['premiereEtape'] as int,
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
      ];
}
