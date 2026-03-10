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
    final String jsonString = await rootBundle
        .loadString('assets/data/${dotenv.env["SLUG_MUSEE"]}.json');
        //.loadString(await _localPath + "/publication.json");

    return Musee.fromJSON(
        jsonDecode(jsonString)
    );
  }
}
