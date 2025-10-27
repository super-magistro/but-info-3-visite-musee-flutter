
import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/carte.dart';

class Decoupe extends Equatable {

  const Decoupe({
    required this.id,
    required this.nom,
    required this.carte,
    required this.niveau,
    required this.defaut,
  });

  factory Decoupe.fromJSON(Map<String, dynamic> json) {
    return Decoupe(
      id: json['id'] as String,
      nom: json['nom'] as String,
      carte: Carte.fromJSON(json['carte'] as Map<String, dynamic>),
      niveau: json['niveau'] as String,
      defaut: json['defaut'] as bool,
    );
  }
  final String id;
  final String nom;
  final Carte carte;
  final String niveau;
  final bool defaut;

  @override
  List<Object?> get props => [
        id,
        nom,
        carte,
        niveau,
        defaut,
      ];
}
