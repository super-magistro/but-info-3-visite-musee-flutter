import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';

import '../repository/image_depuis_scenario_repository.dart';

class InfosCarteParcours {
  final int id;
  final String titre;
  final String descriptionCourte;
  final String descriptionLongue;
  final Future<String> imagePath;
  final int nombreEtapesOuOeuvres;
  final String? duree;
  final List<String> tags;

  InfosCarteParcours(
      {required this.id,
      required this.titre,
      required this.descriptionCourte,
      required this.descriptionLongue,
      required this.imagePath,
      required this.nombreEtapesOuOeuvres,
      this.duree,
      this.tags = const <String>[]});

  factory InfosCarteParcours.fromParcours(Parcours p) {
    return InfosCarteParcours(
      id: int.parse(p.id),
      titre: p.titre,
      descriptionCourte: p.descriptionCourte,
      descriptionLongue: p.description,
      imagePath: Future.value(p.image),
      nombreEtapesOuOeuvres: p.oeuvres.length,
      duree: p.duree.toString(),
      tags: ['Parcours du moment'],
    );
  }

  factory InfosCarteParcours.fromScenarise(ParcoursScenarise p) {
    return InfosCarteParcours(
      id: p.id,
      titre: p.titre,
      descriptionCourte: p.descriptionCourte,
      descriptionLongue: p.descriptionLongue ?? '',
      imagePath: ImageDepuisScenarioRepository()
          .retrouverUneImageDepuisScenario(p.image)
          .then((imageObjet) => imageObjet.url)
          .catchError((_) => ""),
      nombreEtapesOuOeuvres: p.duree,
      duree: null,
      tags: p.tags,
    );
  }
}
