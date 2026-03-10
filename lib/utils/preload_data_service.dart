import 'dart:async';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class PreloadDataService {
  final String assetPath;

  const PreloadDataService({
    required this.assetPath,
  });

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/publication.json');
  }

  Future<void> preloadDataWithApiCall() async {
    final File file = await _localFile;

    try {
      final String slug = dotenv.env['SLUG_MUSEE'] ?? 'museum-de-la-rochelle';
      final url = Uri.parse(
          'https://ns-sae5-y21.labs.iut-larochelle.fr/api/export/legacy?slug=$slug');

      final response = await http.get(url).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        await file.writeAsString(response.body);

        print("API SUCCESS : Fichier sauvegardé localement");
        print("TAILLE : ${response.body.length} octets");
        print(await _localPath + "/publication.json");

        final List<String> lines = response.body.split('\n');
        final int limit = lines.length > 10 ? 10 : lines.length;
        print("APERÇU DU FICHIER : \n${lines.sublist(0, limit).join('\n')}");
      } else {
        throw Exception('Code erreur : ${response.statusCode}');
      }
    } catch (e) {
      print("API ERROR / TIMEOUT : $e");

      if (await file.exists()) {
        final int size = await file.length();
        print(
            "MODE OFFLINE : Utilisation de la copie locale existante ($size octets)");
      } else {
        print(
            "ERREUR CRITIQUE : Aucune donnée API et aucun fichier local trouvé");
      }
    }
  }
}
