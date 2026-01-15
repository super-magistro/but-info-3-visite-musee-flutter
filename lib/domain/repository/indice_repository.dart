import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/indice.dart';

class IndiceRepository {
  Future<List<Indice>> loadIndicesForParcours(String parcoursId) async {
    // On charge le fichier (assure-toi que c'est le bon chemin)
    final jsonString = await rootBundle.loadString(
      'assets/data/indice_exemple.json',
    );

    // Le JSON est maintenant une LISTE d'objets [{}, {}]
    final List<dynamic> data = jsonDecode(jsonString);

    // On cherche l'entrée qui correspond à l'ID du parcours
    final parcoursData = data.firstWhere(
          (element) => element['parcours_id'].toString() == parcoursId,
      orElse: () => null,
    );

    if (parcoursData != null) {
      final List list = parcoursData['indices'];
      return list.map((e) => Indice.fromJson(e)).toList();
    }

    return [];
  }
}