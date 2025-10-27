import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/parcours.dart';

class ParcoursRepository {
  factory ParcoursRepository() => _instance;

  ParcoursRepository._internal();

  static final ParcoursRepository _instance = ParcoursRepository._internal();

  Parcours? recupererOeuvresParcours(String parcoursId, Musee musee) {
    Parcours? parcours;
    for (final element in musee.contenuFr.parcours) {
      if (element.id == parcoursId) {
        parcours = element;
      }
    }

    if (parcours == null) {
      return null;
    }

    for (final element in parcours.oeuvres) {
      for (final oeuvreElem in musee.contenuFr.oeuvres) {
        if (element.oeuvreId == oeuvreElem.id) {
          for (final salleElem in musee.salles) {
            if (salleElem.id == oeuvreElem.salleId) {
              for (final decoupeElem in musee.decoupes) {
                if (salleElem.decoupeId == decoupeElem.id) {
                  salleElem.decoupe = decoupeElem;
                }
              }
              oeuvreElem.salle = salleElem;
            }
          }
          element.oeuvre = oeuvreElem;
        }
      }
    }
    return parcours;
  }
}
