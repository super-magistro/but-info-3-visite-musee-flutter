import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:visite_musee/domain/models/musee.dart';

class PublicationRepository {
  Future<String?> loadAsset(final String path) async {
    try {
      return await rootBundle.loadString(path);
    } catch (e) {
      return null;
    }
  }

  Future<Musee> trouverPublication() async {
    final String jsonString = await rootBundle
        .loadString('assets/data/${dotenv.env["SLUG_MUSEE"]}.json');
    final String jsonScenariseString = await rootBundle
        .loadString('assets/data/parcours-scenarises/parcours-scenarises.json');

    final String jsonImagesString = await rootBundle
        .loadString('assets/data/parcours-scenarises/images.json');

    return Musee.fromJSON(
      jsonDecode(jsonString) as Map<String, dynamic>,
      jsonDecode(jsonScenariseString) as Map<String, dynamic>,
      jsonDecode(jsonImagesString) as Map<String, dynamic>,
    );
  }
}
