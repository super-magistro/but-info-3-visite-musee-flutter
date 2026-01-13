import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../presentation/styles/variables.dart';

class PreloadDataService {
  final String assetPath;

  const PreloadDataService({
    required this.assetPath,
  });

  /**
   * @brief: checks within app asset directory assets/ if the asset file with path assetPath exists
   * @return: true if the file exists, false otherwise
   *
   */
  Future<bool> checkIfAssetExists() async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (e) {
      return false;
    }
  }

  /**
   * @brief: checks within app directory '${path}/' if a publication.json file already exists
   * @return: true if the file exists, false otherwise
   *
   * note: path variable is defined in lib/presentation/styles/variables.dart
   */
  Future<bool> checkIfDataForMuseumHasAlreadyBeenLoaded() async {
    final String check = '${path}/publication.json';
    final File file = File(check);
    return await file.exists();
  }

  /**
   * @brief: pre loads data for entire app from json save file in assets
   */
  Future<void> preloadDataWithJsonPublicationFile() async {
    final bool assetExists = await checkIfAssetExists();
    if (assetExists) {
      try {
        final String jsonString = await rootBundle.loadString(assetPath);
        final String toWrite = '${path}/publication.json';
        final File file = File(toWrite);
        await file.writeAsString(jsonString);
      } catch (e) {
        print(e);
      }
    } else {
      throw Exception('Asset not found');
    }
  }

Future<void> preloadDataWithApiCall() async {


    final Directory directory = await getApplicationDocumentsDirectory();
    final String path = '${directory.path}/publication.json';
    final File file = File(path);

    try {
      print("DÉBUT DU CHARGEMENT API..."); // Log de contrôle
      final String slug = dotenv.env['SLUG_MUSEE'] ?? 'museum-de-la-rochelle';
      final url = Uri.parse(
          'https://ns-sae5-y21.labs.iut-larochelle.fr/api/export/legacy?slug=$slug');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> apiData = json.decode(response.body);

        // 2. Charger et décoder les images
        final String jsonImagesString = await rootBundle
            .loadString('assets/data/parcours-scenarises/images.json');
        final Map<String, dynamic> imagesData = json.decode(jsonImagesString);

        // 3. Charger et décoder les dialogues/scénarios
        final String jsonScenariseString = await rootBundle
            .loadString('assets/data/parcours-scenarises/parcours-scenarises.json');
        final Map<String, dynamic> scenariseData = json.decode(jsonScenariseString);

        // 4. Fusionner tout dans l'objet principal
        // On crée une clé 'scenarisation' qui contient nos fichiers locaux
        apiData['scenarisation'] = {
          'images': imagesData,
          'contenu': scenariseData,
        };

        // 5. Sauvegarde finale
        final String finalJson = json.encode(apiData);
        await file.writeAsString(finalJson);

        print("FUSION RÉUSSIE : API + Images + Scénarios");
        print("FICHIER SAUVEGARDÉ : ${file.path}");

      }
    } catch (e) {
      print("ERREUR PRELOAD : $e");
      // Fallback sur l'asset si l'API échoue
      final String jsonString = await rootBundle.loadString(assetPath);
      await file.writeAsString(jsonString);
    }
}
}

