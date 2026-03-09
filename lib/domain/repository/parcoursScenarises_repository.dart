import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';

class ParcoursScenarisesRepository {
  factory ParcoursScenarisesRepository() => _instance;

  ParcoursScenarisesRepository._internal();

  static final ParcoursScenarisesRepository _instance =
      ParcoursScenarisesRepository._internal();

  ParcoursScenarise? recupererOeuvresParcoursScenarise(
      int parcoursId, Musee musee) {
    ParcoursScenarise? parcours;
    for (final element in musee.contenuScenarise!.parcoursScenarises) {
      if (element.id == parcoursId) {
        parcours = element;
      }
    }
    if (parcours == null) {
      return null;
    }
    return parcours;
  }
}
