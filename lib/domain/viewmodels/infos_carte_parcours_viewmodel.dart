import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';

class InfosCarteParcours {
  final int id;
  final String titre;
  final String descriptionCourte;
  final String descriptionLongue;
  final String imagePath;
  final int nombreEtapesOuOeuvres;
  final String? duree;
  final double? note;
  final int? nbNote;
  final int? temps;
  final List<String> tags;

  InfosCarteParcours(
      {required this.id,
      required this.titre,
      required this.descriptionCourte,
      required this.descriptionLongue,
      required this.imagePath,
      required this.nombreEtapesOuOeuvres,
      this.duree,
      this.note,
      this.nbNote,
      this.temps,
      this.tags = const <String>[]});

  factory InfosCarteParcours.fromParcours(Parcours p) {
    return InfosCarteParcours(
      id: int.parse(p.id),
      titre: p.titre,
      descriptionCourte: p.descriptionCourte,
      descriptionLongue: p.description,
      imagePath: p.image,
      nombreEtapesOuOeuvres: p.oeuvres.length,
      duree: p.duree.toString(),
      tags: ['Parcours du moment'],
    );
  }

  factory InfosCarteParcours.fromScenarise(ParcoursScenarise p) {
    return InfosCarteParcours(
      id: int.parse(p.id),
      titre: p.titre,
      descriptionCourte: p.descriptionCourte,
      descriptionLongue: p.descriptionLongue ?? '',
      imagePath: p.image,
      nombreEtapesOuOeuvres: p.duree,
      duree: null,
      note: p.notation,
      temps: p.temps,
      nbNote: p.nbNotation,
      tags: p.tags,
    );
  }
}
