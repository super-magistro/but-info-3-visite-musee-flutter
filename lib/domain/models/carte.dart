// ignore_for_file: avoid_dynamic_calls
import 'package:equatable/equatable.dart';

class Carte extends Equatable {
  const Carte({
    required this.titre,
    required this.auteur,
  });

  factory Carte.fromJSON(final Map<String, dynamic> json) => Carte(
        titre: json['url'].split('/').last as String,
        auteur: json['auteur'] as String,
      );

  final String titre;
  final String auteur;

  @override
  List<Object?> get props => <Object?>[
        titre,
        auteur,
      ];
}
