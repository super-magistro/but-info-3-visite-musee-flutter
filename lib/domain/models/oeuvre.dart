// ignore_for_file: avoid_dynamic_calls

import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/anecdotes.dart';
import 'package:visite_musee/domain/models/audio.dart';
import 'package:visite_musee/domain/models/coordonnees.dart';
import 'package:visite_musee/domain/models/image_focus.dart';
import 'package:visite_musee/domain/models/image_principale.dart';
import 'package:visite_musee/domain/models/salle.dart';

// ignore: must_be_immutable
class Oeuvre extends Equatable {
  Oeuvre({
    required this.imagePrincipale,
    required this.salleId,
    required this.audios,
    required this.localisation,
    required this.nom,
    required this.description,
    required this.imageDeBase,
    required this.anecdotesHorsParcours,
    this.date,
    this.id,
    this.auteur,
    this.salle,
    this.imageLocalisation,
    this.coordonnees,
    this.vue = false,
  });

  factory Oeuvre.fromJSON(
      final Map<String, dynamic> json, List<dynamic> balises) {
    Coordonnees? coord;

    if (json['coordonnees'] == null) {
      coord = null;
    } else {
      coord = Coordonnees.fromJSON(json['coordonnees']);
    }
    return Oeuvre(
      nom: json['nom'] as String,
      description: json['description'] as String,
      salleId: json['salle'],
      anecdotesHorsParcours: List<Map<String, dynamic>>.from(
        json['anecdotesHorsParcours'] as Iterable<dynamic>? ?? <dynamic>[],
      ).map(Anecdotes.fromJson).toList(),
      date: json['date'] as String?,
      localisation: json['localisation'] as String?,
      imageLocalisation: json['imageLocalisation']['url']?.split('/').last,
      id: json['id'] as String?,
      auteur: json['auteur'] as String?,
      imageDeBase: ImageDeBase.fromJSON(
        json['imageOeuvre']['imageDeBase'] as Map<String, dynamic>,
      ),
      imagePrincipale: ImagePrincipale.fromJSON(
        json['imageOeuvre']['imagePrincipale'] as Map<String, dynamic>,
      ),
      audios: List<dynamic>.from(json['audios'] as List<dynamic>)
          .map((final dynamic e) => Audio.fromJSON(e as Map<String, dynamic>))
          .toList(),
      coordonnees: coord,
    );
  }

  final String nom;
  final String description;
  final List<Anecdotes> anecdotesHorsParcours;
  final String? date;
  final String? localisation;
  final String? imageLocalisation;
  final String? id;
  final String? auteur;
  final ImagePrincipale imagePrincipale;
  final ImageDeBase imageDeBase;
  final String? salleId;
  final bool vue;

  Salle? salle;
  final List<Audio> audios;
  final Coordonnees? coordonnees;

  @override
  List<Object?> get props => <Object?>[
        nom,
        description,
        anecdotesHorsParcours,
        date,
        localisation,
        imageLocalisation,
        id,
        auteur,
        imagePrincipale,
        salleId,
        salle,
        coordonnees,
      ];
}
