import 'dart:convert';
import 'dart:io';

import 'package:visite_musee/domain/models/image_depuis_scenario.dart';

import '../../presentation/styles/variables.dart';
import '../models/musee.dart';

class ImageDepuisScenarioRepository {
  Future<ImageDepuisScenario> retrouverUneImageDepuisScenario(
      final int i) async {
    List<ImageDepuisScenario> listeImagesDepuisScenario;
    try {
      final publicationFile = File('${path}publication.json');
      final String res = await publicationFile.readAsString();
      final Map<String, dynamic> json = jsonDecode(res);

      final publicationFileScenarise =
          File('assets/data/parcours-scenarises/parcours-scenarises.json');
      final String resScenarise = await publicationFileScenarise.readAsString();
      final Map<String, dynamic> jsonScenarise = jsonDecode(resScenarise);

      final imageDepuisScenarioFile =
          File('assets/data/parcours-scenarises/images.json');
      final String resImages = await imageDepuisScenarioFile.readAsString();
      final Map<String, dynamic> jsonImages = jsonDecode(resImages);

      listeImagesDepuisScenario =
          Musee.fromJSON(json, jsonScenarise, jsonImages)
                  .contenuScenarise
                  ?.images ??
              [];

      for (final ImageDepuisScenario element in listeImagesDepuisScenario) {
        if (element.id == i) {
          return element;
        }
      }
      throw Exception();
    } on Exception {
      throw Exception();
    }
  }
}
