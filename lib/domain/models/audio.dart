// ignore_for_file: avoid_dynamic_calls
import 'package:equatable/equatable.dart';

class Audio extends Equatable {
  const Audio({
    required this.titre,
    this.auteur,
  });

  factory Audio.fromJSON(final Map<String, dynamic> json) => Audio(
        titre: json['url'].split('/').last as String?,
        auteur: json['auteur'] as String?,
      );

  final String? titre;
  final String? auteur;

  @override
  List<Object?> get props => <Object?>[
        titre,
        auteur,
      ];
}
