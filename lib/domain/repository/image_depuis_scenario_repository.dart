import 'dart:convert';

import 'package:flutter/services.dart'; // Nécessaire pour rootBundle
import 'package:visite_musee/domain/models/image_depuis_scenario.dart';

class ImageDepuisScenarioRepository {
  Future<ImageDepuisScenario> retrouverUneImageDepuisScenario(
      final int idRecherche) async {
    try {
      final String response = await rootBundle
          .loadString('assets/data/parcours-scenarises/images.json');
      final Map<String, dynamic> data =
          jsonDecode(response) as Map<String, dynamic>;
      final List<dynamic> imagesList = data['images'] as List<dynamic>;

      final Map<String, dynamic> imageJson = imagesList.firstWhere(
        (element) => element['id'] == idRecherche,
        orElse: () => null,
      );

      if (imageJson == null) {
        throw Exception(
            "Image avec l'id $idRecherche introuvable dans le JSON");
      }

      return ImageDepuisScenario.fromJSON(imageJson);
    } catch (e) {
      print("Erreur Repository Image: $e");
      throw Exception("Impossible de charger l'image id: $idRecherche");
    }
  }
}
