import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:visite_musee/domain/models/salle.dart';

import '../models/musee.dart';

class SalleRepository {
  Future<List<Salle>> retrouverToutesLesSalles() async {
    try {
      final Directory directory = await getApplicationDocumentsDirectory();
      final String path = '${directory.path}/publication.json';
      print(
          "*********** salle_repository: retrouverToutesLesSalles() --- fichier json: ${path.toString()}");
      final String res = await rootBundle.loadString(path);
      final Map<String, dynamic> json = jsonDecode(res);
      return Musee.fromJSON(json).salles;
    } on Exception {
      throw Exception();
    }
  }

  Future<Salle> retrouverUneSalle(String id) async {
    Salle salle = Salle(id: '', nom: '', decoupeId: '');
    try {
      final Directory directory = await getApplicationDocumentsDirectory();
      final String path = '${directory.path}/publication.json';
      final String res = await rootBundle.loadString(path);
      final Map<String, dynamic> json = jsonDecode(res);
      final List<Salle> salles = Musee.fromJSON(json).salles;
      for (final Salle element in salles) {
        if (element.id == id) {
          return element;
        }
      }
      throw Exception();
    } on Exception {
      throw Exception();
    }
  }
}
