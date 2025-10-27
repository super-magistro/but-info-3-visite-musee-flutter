import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:visite_musee/domain/models/actualite.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/styles/variables.dart';
import 'package:visite_musee/utils/connectivity_interface.dart';

class ActualiteRepository {
  final String mediasURL = 'https://www.alienor.org/';

  Future<List<Actualite>> recupererActualites() async {
    try {
      final String? idMusee = dotenv.env['ALIENOR_ID_MUSEE'];
      final bool isConnected =
          await getIt<ConnectivityInterface>().isConnected();
      if (isConnected) {

        // On aimerais filtrer sur le type de l'actualité mais à l'air de le permettre mais non en réalité
        final Uri apiUrl = Uri.parse(
          'https://www.alienor.org/melis/api/flkVPmExlyNlh3BK/Events/service/MelisCmsNewsService/getNewsList',
        );
        final Map<String, String> bodyData = <String, String>{
          'status': '',
          'langId': '',
          'dateMin': '',
          'dateMax': '',
          'publishDateMin': '',
          'publishDateMax': '',
          'unpublishFilter': 'true',
          'start': '',
          'limit': '',
          'orderColumn': '',
          'order': '',
          'siteId': '',
          'search': '',
        };

        final String bodyEncode = bodyData.keys.map((final String key) {
          final String keyEncode = Uri.encodeComponent(key);
          final String valeurEncode = Uri.encodeComponent(bodyData[key]!);
          return '$keyEncode=$valeurEncode';
        }).join('&');

        // On récupère les actualités depuis un POST
        final http.Response res = await http.post(
          apiUrl,
          headers: <String, String>{
            'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
          },
          body: bodyEncode,
        );

        final Map<String, dynamic> json = jsonDecode(res.body);
        final List<Map<String, dynamic>> responseList =
            List<Map<String, dynamic>>.from(json['response'] as List<dynamic>);



        // On filtre aprés la requête car on ne peux avant à cause de l'API qui ne permet pas de filtrer sur le type de l'actualité
        final List<Actualite> actualites = responseList
            .map(
              (final dynamic item) =>
                  Actualite.fromJSON(item as Map<String, dynamic>),
            )
            .where(
              (final Actualite actualite) =>
                  actualite.idMusee == idMusee && actualite.type == 'PUBLIC',
            )
            .toList();
        final List<Map<String, dynamic>> dataFiltree = responseList
            .where(
              (final Map<String, dynamic> obj) =>
                  obj['ame_museum_id'] == idMusee &&
                  obj['cnews_type'] == 'PUBLIC',
            )
            .toList();
        final String data = jsonEncode(dataFiltree);
        await enregistrerJson(data);

        String nomFichier = '';
        for (final Actualite actualite in actualites) {
          if (actualite.imagesURL.isNotEmpty) {
            for (String? media in actualite.imagesURL) {
              if (media != null && media.isNotEmpty) {
                nomFichier = basename(media);
                await enregistrerMedia(media, nomFichier);
                media = nomFichier;
              }
            }
          }
        }

        return actualites;
      } else {
        final String file = await File('$path/actualites.json').readAsString();
        final List<Map<String, dynamic>> data =
            List<Map<String, dynamic>>.from(jsonDecode(file));
        final List<Actualite> actualites = data
            .map(
              (final dynamic item) =>
                  Actualite.fromJSON(item as Map<String, dynamic>),
            )
            .where(
              (final Actualite actualite) =>
                  actualite.idMusee == idMusee && actualite.type == 'PUBLIC',
            )
            .toList();
        return actualites;
      }
    } on Exception catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la récupération des actualités : $e');
      }
      rethrow;
    }
  }

  Future<void> enregistrerMedia(
    final String cheminFichier,
    final String nomFichier,
  ) async {
    try {
      final http.Response response =
          await http.get(Uri.parse(mediasURL + cheminFichier));
      final Uint8List imageData = response.bodyBytes;
      final String imagePath = '$path/$nomFichier';
      final File imageFile = File(imagePath);
      await imageFile.writeAsBytes(imageData);
    } on Exception catch (e) {
      if (kDebugMode) {
        print("Erreur lors de l'enregistrement du média : $e");
      }
      rethrow;
    }
  }

  Future<void> enregistrerJson(final String data) async {
    try {
      final File file = File('$path/actualites.json');
      await file.writeAsString(data);
    } on Exception catch (e) {
      if (kDebugMode) {
        print("Erreur lors de l'enregistrement du fichier JSON : $e");
      }
      rethrow;
    }
  }
}
