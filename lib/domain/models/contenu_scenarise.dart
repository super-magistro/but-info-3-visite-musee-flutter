import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';

import 'image_depuis_scenario.dart';

class ContenuScenarise extends Equatable {
  final List<ParcoursScenarise> parcoursScenarises;
  final List<ImageDepuisScenario> images;

  const ContenuScenarise({
    required this.parcoursScenarises,
    required this.images,
  });

  factory ContenuScenarise.fromJSON(
      final Map<String, dynamic> json, final Map<String, dynamic> jsonImages) {
    try {
      print("nb parcours : ${List<Map<String, dynamic>>.from(
        json['parcours'] as Iterable<dynamic>,
      ).map(ParcoursScenarise.fromJSON).toList().length}");
      return ContenuScenarise(
        parcoursScenarises: List<Map<String, dynamic>>.from(
          json['parcours'] as Iterable<dynamic>,
        ).map(ParcoursScenarise.fromJSON).toList(),
        images: List<Map<String, dynamic>>.from(
          (jsonImages['images'] as List<dynamic>? ?? []),
        ).map(ImageDepuisScenario.fromJSON).toList(),
      );
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  List<Object?> get props => [parcoursScenarises];
}
