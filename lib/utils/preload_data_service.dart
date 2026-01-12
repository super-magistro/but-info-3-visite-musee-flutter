import 'dart:io';

import 'package:flutter/services.dart';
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

  /// @todo: la version de la fonction qui fait un appel api
// Future<void> preloadDataWithApiCall() async {
//   if (!hasDataForMuseumAlreadyBeenLoaded) {
//
//   }
// }
}
