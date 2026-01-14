import '../models/oeuvre_parcours.dart';

abstract class ParcoursInterface {
  String get idUnique;

  String get titre;

  List<OeuvreParcours> get listeOeuvres;

  String? get cadrePhotoParcours;

  String get imageParcours;

  String? get idSuggere;

  int get dureeParcours;

  bool get isScenarise;
}
