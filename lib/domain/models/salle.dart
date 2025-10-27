

import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/decoupe.dart';

// ignore: must_be_immutable
class Salle extends Equatable {

  Salle({
    required this.id,
    required this.nom,
    required this.decoupeId,
    this.decoupe,
  });

  factory Salle.fromJSON(Map<String, dynamic> json) {

    return Salle(
      id: json['id'] as String,
      nom: json['nom'] as String,
      decoupeId: json['decoupe'] as String,
    );
  }
  final String id;
  final String nom;
  final String decoupeId;
  Decoupe? decoupe;

  @override
  List<Object?> get props => [
        id,
        nom,
        decoupeId,
        decoupe,
      ];
}
