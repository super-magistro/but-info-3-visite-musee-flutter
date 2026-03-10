import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:visite_musee/domain/models/musee.dart';

class PublicationRepository {
  Future<String?> loadAsset(final String path) async {
    try {
      return await rootBundle.loadString(path);
    } catch (e) {
      return null;
    }
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<Musee> trouverPublication() async {
    String jsonString = "";

    try {
      // 1. On cherche d'abord le fichier téléchargé par l'API (publication.json)
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/publication.json');

      if (await file.exists()) {
        jsonString = await file.readAsString();
        print(
            "✅ Données chargées avec succès depuis le stockage local (publication.json) !");
      }
    } catch (e) {
      print("⚠️ Impossible de lire le fichier local : $e");
    }

    // 2. Si le fichier local n'existe pas ou est vide, on prend l'asset natif
    if (jsonString.isEmpty) {
      final slug = dotenv.env["SLUG_MUSEE"];
      print(
          "📦 Données locales introuvables. Chargement de secours depuis assets/data/$slug.json");
      jsonString = await rootBundle.loadString('assets/data/$slug.json');
    }

    // 3. On parse le JSON en objet Musee
    return Musee.fromJSON(jsonDecode(jsonString));
  }
}
