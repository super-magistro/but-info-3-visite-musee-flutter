import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:visite_musee/domain/models/musee.dart';

// ignore_for_file: avoid_catches_without_on_clauses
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
    return Musee.fromJSON(jsonDecode(jsonString) as Map<String, dynamic>,
        jsonDecode(jsonScenariseString) as Map<String, dynamic>);
  }
}
