// ignore_for_file: avoid_dynamic_calls
import 'package:equatable/equatable.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:visite_musee/domain/models/contenu_langue.dart';
import 'package:visite_musee/domain/models/decoupe.dart';
import 'package:visite_musee/domain/models/salle.dart';

import 'contenu_scenarise.dart';

class Musee extends Equatable {
  const Musee({
    required this.nom,
    required this.logo,
    required this.imageDemarrage,
    required this.decoupes,
    required this.salles,
    required this.contenuFr,
    required this.imageVisiteLibre,
    required this.creditsPhoto,
    required this.versionPublication,
    required this.urlAvatar,
    required this.nomAvatar,
    this.contenuScenarise,
  });

  factory Musee.fromJSON(
    final Map<String, dynamic> json, [
    final Map<String, dynamic>? jsonScenarise,
    final Map<String, dynamic>? jsonScenariseImage,
  ]) {
    // print(
    //     "*********** musee: Musee.fromJSON() --- données découpes brutes: ${List<Map<String, dynamic>>.from(
    //   json['contenu']['decoupes'] as Iterable<dynamic>,
    // ).map(Decoupe.fromJSON).toList()}");
    try {
      dotenv.env['COULEUR_MUSEE'] =
          json['metadonnees']['couleurMusee'] as String;
      return Musee(
        versionPublication: json['version'] as String,
        nom: json['metadonnees']['nomMusee'] as String,
        logo: json['metadonnees']['logo'] as String,
        imageDemarrage: json['metadonnees']['imageDemarrage'] as String,
        decoupes: List<Map<String, dynamic>>.from(
          json['contenu']['decoupes'] as Iterable<dynamic>,
        ).map(Decoupe.fromJSON).toList(),
        salles: List<Map<String, dynamic>>.from(
          json['contenu']['salles'] as Iterable<dynamic>,
        ).map(Salle.fromJSON).toList(),
        contenuFr: ContenuLangue.fromJSON(
          json['contenu']['Fr'] as Map<String, dynamic>,
        ),
        imageVisiteLibre:
            (json['metadonnees']['imageVisiteLibre'] ?? '').split('/').last,
        creditsPhoto: json['metadonnees']['creditsPhotographiques'] as String,
        urlAvatar: (json['metadonnees']['urlAvatar'] ?? '').split('/').last,
        nomAvatar: json['metadonnees']['nomAvatar'] as String,
        contenuScenarise: jsonScenarise != null
            ? ContenuScenarise.fromJSON(
                jsonScenarise,
                jsonScenariseImage ?? {},
              )
            : null,
      );
    } on Exception catch (_) {
      throw Exception('Impossible de créer un objet Musee à partir du JSON');
    }
  }

  final String nom;
  final String logo;
  final String imageDemarrage;
  final List<Decoupe> decoupes;
  final List<Salle> salles;
  final ContenuLangue contenuFr;
  final String imageVisiteLibre;
  final String versionPublication;
  final String creditsPhoto;
  final String urlAvatar;
  final String nomAvatar;
  final ContenuScenarise? contenuScenarise;

  @override
  List<Object?> get props => <Object?>[
        nom,
        logo,
        imageDemarrage,
        decoupes,
        salles,
        contenuFr,
        imageVisiteLibre,
        versionPublication,
        creditsPhoto,
        urlAvatar,
        nomAvatar,
        contenuScenarise,
      ];

  void hydrater() {
    final mapDecoupes = {for (var d in decoupes) d.id.toString(): d};
    final mapSalles = {for (var s in salles) s.id.toString(): s};
    // Map de toutes les oeuvres pour les retrouver facilement par ID
    final mapOeuvresReference = {
      for (var o in contenuFr.oeuvres) o.id.toString(): o
    };

    // 1. Lier Salles -> Découpes
    for (var salle in salles) {
      salle.decoupe = mapDecoupes[salle.decoupeId.toString()];
    }

    // 2. Lier Oeuvres Classiques -> Salles
    for (var oeuvre in contenuFr.oeuvres) {
      if (oeuvre.salleId != null) {
        oeuvre.salle = mapSalles[oeuvre.salleId.toString()];
      }
    }

    // 3. Lier les Oeuvres des PARCOURS SCÉNARISÉS
    if (contenuScenarise != null) {
      for (var parcours in contenuScenarise!.parcoursScenarises) {
        for (var oeuvreParcours in parcours.oe) {
          // On récupère l'oeuvre complète depuis la liste de référence du musée
          final oeuvreComplete =
              mapOeuvresReference[oeuvreParcours.oeuvreId.toString()];

          if (oeuvreComplete != null) {
            // On injecte l'oeuvre hydratée dans le parcours
            oeuvreParcours.oeuvre = oeuvreComplete;
            // Et on s'assure que la salle est bien là aussi
            oeuvreParcours.salle = oeuvreComplete.salle;
          }
        }
      }
    }
  }
}
