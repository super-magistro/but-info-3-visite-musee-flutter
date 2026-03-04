import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle, ByteData;
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class PhotoService {

  static Future<String> processAndSave({
    required File originalFile,
    required String nomParcours,
    required String nomMusee,
    String? frameAssetPath,
  }) async {

    // 1. Génération du chemin (Thread principal)
    final String finalPath = await _generateFilePath(
        nomParcours: nomParcours,
        nomMusee: nomMusee
    );

    // 2. Pas de cadre = copie instantanée
    if (frameAssetPath == null) {
      await originalFile.copy(finalPath);
      return finalPath;
    }

    // 3. Préparation des données pour l'Isolate (Thread principal)
    // On DOIT charger l'asset ici, car rootBundle ne marche pas dans un Isolate
    final ByteData assetData = await rootBundle.load(frameAssetPath);
    final Uint8List frameBytes = assetData.buffer.asUint8List();
    final String originalFilePath = originalFile.path;

    // 4. Lancement du traitement lourd en arrière-plan (Isolate)
    // L'interface de l'application restera parfaitement fluide pendant ce temps !
    final bool success = await Isolate.run(() async {
      try {
        // Lecture des octets de la photo (I/O autorisé dans l'Isolate)
        final Uint8List originalBytes = await File(originalFilePath).readAsBytes();

        img.Image? originalPhoto = img.decodeImage(originalBytes);
        img.Image? frameImage = img.decodeImage(frameBytes);

        if (originalPhoto != null && frameImage != null) {
          originalPhoto = img.bakeOrientation(originalPhoto);

          img.Image resizedFrame = img.copyResize(
            frameImage,
            width: originalPhoto.width,
            height: originalPhoto.height,
          );

          img.compositeImage(originalPhoto, resizedFrame);

          // Sauvegarde
          final File finalFile = File(finalPath);
          await finalFile.writeAsBytes(img.encodeJpg(originalPhoto, quality: 90));
          return true; // Succès
        }
        return false; // Échec du décodage
      } catch (e) {
        // Si erreur dans l'Isolate, on l'attrape proprement
        return false;
      }
    });

    // 5. Gestion du fallback si l'Isolate a échoué
    if (!success) {
      await originalFile.copy(finalPath);
    }

    return finalPath;
  }

  // (Ta méthode _generateFilePath reste exactement la même)
  static Future<String> _generateFilePath({
    required String nomParcours,
    required String nomMusee,
  }) async {
    final String parcoursSafe = nomParcours.replaceAll(RegExp(r'[^a-zA-Z0-9\-_]'), '_');
    final String museeSafe = nomMusee.replaceAll(RegExp(r'[^a-zA-Z0-9\-_]'), '_');

    final directory = await getApplicationDocumentsDirectory();
    final folderName = '$parcoursSafe-$museeSafe';
    final folderPath = path.join(directory.path, folderName);

    final savedDir = Directory(folderPath);
    if (!await savedDir.exists()) {
      await savedDir.create(recursive: true);
    }

    final now = DateTime.now();
    final formatter = DateFormat('dd-MM-yyyy');
    final dateStr = formatter.format(now);
    final fileName = '$dateStr-$parcoursSafe-$museeSafe-${now.millisecond}.jpg';

    return path.join(folderPath, fileName);
  }
}