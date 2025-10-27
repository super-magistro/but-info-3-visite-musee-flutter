// ignore_for_file: avoid_dynamic_calls
import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/image_musee.dart';

class ImageDeBase extends Equatable implements ImageMusee {
  const ImageDeBase({
    required this.nom,
    this.id,
    this.auteur,
    this.legende,
  });

  factory ImageDeBase.fromJSON(final Map<String, dynamic> json) => ImageDeBase(
        id: json['id'].toString(),
        nom: json['url'].split('/').last as String,
        auteur: json['auteur'] as String?,
        legende: json['legende'] as String?,
      );

  final String? id;
  @override
  final String nom;
  final String? auteur;
  final String? legende;

  @override
  List<Object?> get props => <Object?>[
        id,
        nom,
        auteur,
        legende,
      ];
}
