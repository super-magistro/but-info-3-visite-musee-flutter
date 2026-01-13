import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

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
    final Directory directory = await getApplicationDocumentsDirectory();
    final String path = '${directory.path}/publication.json';
    final File file = File(path);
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

        final Directory baseDir = await getApplicationDocumentsDirectory();
        final String path = '${baseDir.path}/publication.json';
        final File file = File(path);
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
        await file.writeAsString(response.body);
        print("FICHIER SAUVEGARDÉ : ${file
            .path}"); // Vérifie ce chemin dans ta console
        print("TAILLE DU FICHIER : ${response.body.length} octets");
      }
    } catch (e) {
      print("ERREUR PRELOAD : $e");
      // Fallback sur l'asset si l'API échoue
      final String jsonString = await rootBundle.loadString(assetPath);
      await file.writeAsString(jsonString);
    }
}
}

