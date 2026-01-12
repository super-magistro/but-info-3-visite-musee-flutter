import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/styles/variables.dart';

class OeuvreRepository {
  Future<Oeuvre> retrouverUneOeuvre(final String i) async {
    List<Oeuvre> listeOeuvres;
    try {
      final publicationFile = File('${path}publication.json');
      print(
          "*********** oeuvre_repository: retrouverUneOeuvre() --- fichier json: ${publicationFile.path.toString()}");

      final String res = await publicationFile.readAsString();
      final Map<String, dynamic> json = jsonDecode(res);
      listeOeuvres = Musee.fromJSON(json).contenuFr.oeuvres;

      for (final Oeuvre element in listeOeuvres) {
        if (element.id == i) {
          return element;
        }
      }
      throw Exception();
    } on Exception {
      throw Exception();
    }
  }

  Future<List<Oeuvre>> retrouverTousLesOeuvres() async {
    try {
      final Directory directory = await getApplicationDocumentsDirectory();
      final String path = '${directory.path}/publication.json';
      print(
          "*********** oeuvre_repository: retrouverTousLesOeuvres() --- fichier json: ${path.toString()}");
      final String res = await rootBundle.loadString(path);
      final Map<String, dynamic> json = jsonDecode(res);

      return Musee.fromJSON(json).contenuFr.oeuvres;
    } on Exception {
      throw Exception();
    }
  }
}
