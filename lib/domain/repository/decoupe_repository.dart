import 'dart:convert';
import 'dart:io';

import 'package:visite_musee/domain/models/decoupe.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/styles/variables.dart';

class DecoupeRepository {
  Future<Map<Decoupe, List<Oeuvre>>> retrouverPaireDecoupOeuvres() async {
    final pairDecoupeOeuvres = <Decoupe, List<Oeuvre>>{};

    try {
      final file = await File('$path/publication.json').readAsString();

      final json = jsonDecode(file);

      final decoupes = Musee.fromJSON(json as Map<String, dynamic>).decoupes;
      final salles = Musee.fromJSON(json).salles;
      final oeuvres = Musee.fromJSON(json).contenuFr.oeuvres;

      for (final decoupe in decoupes) {
        final listeOeuvres = <Oeuvre>[];
        for (final salle in salles) {
          if (salle.decoupeId == decoupe.id) {
            for (final oeuvre in oeuvres) {
              if (oeuvre.salleId == salle.id) {
                listeOeuvres.add(oeuvre);
              }
            }
          }
        }
        pairDecoupeOeuvres[decoupe] = listeOeuvres;
      }
      return pairDecoupeOeuvres;
    } catch (e) {
      throw Exception();
    }
  }
}
