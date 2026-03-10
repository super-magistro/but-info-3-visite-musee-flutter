import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';

class ParcoursScenarisesRepository {
  factory ParcoursScenarisesRepository() => _instance;

  ParcoursScenarisesRepository._internal();

  static final ParcoursScenarisesRepository _instance =
      ParcoursScenarisesRepository._internal();

  ParcoursScenarise? recupererOeuvresParcoursScenarise(
      String parcoursId, Musee musee) {
    ParcoursScenarise? parcours;
    for (final element in musee.contenuFr.parcoursScenarise) {
      if (element.id.toString() == parcoursId.toString()) {
        parcours = element;
        break;
      }
    }
    
    if (parcours == null) {
      return null;
    }

    for (final element in parcours.oe) {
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
