import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class MediaSyncService {

  static Future<void> synchroniserImages() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      const String apiBaseUrl = 'http://10.0.2.2:8000';

      final listResponse = await http.get(Uri.parse('$apiBaseUrl/api/media-list'));

      if (listResponse.statusCode == 200) {
        // Symfony nous répond avec une liste, ex: ["freaky.jpg", "data/images/logo.png"]
        List<dynamic> toutesLesImages = json.decode(listResponse.body);

        // ON BOUCLE SUR TOUTE LA LISTE
        for (String nomImage in toutesLesImages) {
          final safeFilename = nomImage.replaceAll('/', '_');
          final localFile = File('${directory.path}/$safeFilename');

          // Si on l'a déjà, on passe
          if (await localFile.exists()) continue;

          // Sinon on demande le lien sécurisé
          final sfResponse = await http.get(Uri.parse('$apiBaseUrl/api/media/$nomImage'));
          if (sfResponse.statusCode == 200) {
            final data = json.decode(sfResponse.body);
            final minioUrl = data['url'];

            // On télécharge et on sauvegarde
            final imageResponse = await http.get(Uri.parse(minioUrl));
            if (imageResponse.statusCode == 200) {
              await localFile.writeAsBytes(imageResponse.bodyBytes);
              debugPrint("Nouvelle image téléchargée : $nomImage");
            }
          }
        }
      }
    } catch (e) {
      debugPrint("⚠️ Mode hors-ligne actif ou erreur : $e");
    }
  }
}
