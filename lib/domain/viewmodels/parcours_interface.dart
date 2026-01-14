import '../models/oeuvre_parcours.dart';

abstract class ParcoursInterface {
  String get idUnique;

  String get titre;

  List<OeuvreParcours> get listeOeuvres;

  String? get cadrePhoto;

  String get imageParcours;

  String? get idSuggere;

  int get dureeParcours;

  bool get isScenarise;
}
