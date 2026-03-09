import 'package:equatable/equatable.dart';

class ImageDepuisScenario extends Equatable {
  final int id;
  final String url;
  final String? auteur;
  final String? signature;
  final String? legende;

  const ImageDepuisScenario({
    required this.id,
    required this.url,
    this.auteur,
    this.signature,
    this.legende,
  });

  factory ImageDepuisScenario.fromJSON(final Map<String, dynamic> json) {
    try {
      final ImageDepuisScenario image = ImageDepuisScenario(
        id: json['id'] as int,
        url: json['url'] as String,
        auteur: json['auteur'] as String?,
        signature: json['signature'] as String?,
        legende: json['legende'] as String?,
      );
      return image;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        url,
        auteur,
        signature,
        legende,
      ];
}
