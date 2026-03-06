import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:visite_musee/domain/models/musee.dart';

import '../../presentation/styles/variables.dart';

class PublicationRepository {
  Future<String?> loadAsset(final String path) async {
    try {
      return await rootBundle.loadString(path);
    } catch (e) {
      return null;
    }
  }

  Future<Musee> trouverPublication() async {
    // final String jsonString = await rootBundle
    //     .loadString('assets/data/${dotenv.env["SLUG_MUSEE"]}.json');
    final String jsonString =
        await File('${path}/publication.json').readAsString();
    print("json string: $jsonString");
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
