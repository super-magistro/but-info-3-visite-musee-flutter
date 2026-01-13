import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle, ByteData;
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class PhotoService {

  /// Génère le chemin, fusionne le cadre si nécessaire et sauvegarde le fichier final
  static Future<String> processAndSave({
    required File originalFile,
    required String nomParcours,
    required String nomMusee,
    String? frameAssetPath,
  }) async {

    // 1. Génération du chemin de destination propre
    final String finalPath = await _generateFilePath(
        nomParcours: nomParcours,
        nomMusee: nomMusee
    );

    // 2. Si pas de cadre, on copie juste le fichier (copie simple et rapide)
    if (frameAssetPath == null) {
      await originalFile.copy(finalPath);
      return finalPath;
    }

    // 3. Si cadre : Traitement d'image (Lourd)
    final bytes = await originalFile.readAsBytes();
    img.Image? originalPhoto = img.decodeImage(bytes);

    final ByteData assetData = await rootBundle.load(frameAssetPath);
    final Uint8List assetBytes = assetData.buffer.asUint8List();
    img.Image? frameImage = img.decodeImage(assetBytes);

    if (originalPhoto != null && frameImage != null) {
      // Correction orientation (ex: photo prise en portrait)
      originalPhoto = img.bakeOrientation(originalPhoto);

      // On redimensionne le cadre pour qu'il matche la photo
      img.Image resizedFrame = img.copyResize(
        frameImage,
        width: originalPhoto.width,
        height: originalPhoto.height,
      );

      // Fusion
      img.compositeImage(originalPhoto, resizedFrame);

      // Sauvegarde du résultat final
      final File finalFile = File(finalPath);
      await finalFile.writeAsBytes(img.encodeJpg(originalPhoto, quality: 90));

      return finalPath;
    } else {
      // Sécurité : si le traitement échoue, on sauvegarde au moins la photo originale
      await originalFile.copy(finalPath);
      return finalPath;
    }
  }

  /// Méthode privée (interne) pour gérer les dossiers et noms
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