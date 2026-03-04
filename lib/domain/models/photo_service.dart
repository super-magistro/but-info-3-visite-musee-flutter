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

    // 1. Génération du chemin
    final String finalPath = await _generateFilePath(
        nomParcours: nomParcours,
        nomMusee: nomMusee
    );

    // 2. Pas de cadre = copie instantanée ultra-rapide
    if (frameAssetPath == null) {
      await originalFile.copy(finalPath);
      return finalPath;
    }

    // 3. Préparation pour l'Isolate (Lecture de l'asset ici)
    final ByteData assetData = await rootBundle.load(frameAssetPath);
    final Uint8List frameBytes = assetData.buffer.asUint8List();
    final String originalFilePath = originalFile.path;

    // 4. Lancement du traitement lourd en arrière-plan
    final bool success = await Isolate.run(() async {
      try {
        final Uint8List originalBytes = await File(originalFilePath).readAsBytes();

        // 🔥 OPTIMISATION 1 : On force le décodage JPG/PNG direct (plus rapide que decodeImage)
        img.Image? originalPhoto = img.decodeJpg(originalBytes);
        if (originalPhoto == null) return false;

        // 🔥 OPTIMISATION 2 : Orientation AVANT le redimensionnement
        originalPhoto = img.bakeOrientation(originalPhoto);

        // 🔥 OPTIMISATION 3 (LA PLUS IMPORTANTE) : Downscaling !
        // On limite la plus grande dimension à 1200px.
        // L'image finale fera par exemple 1200x900 au lieu de 4000x3000.
        // Temps de calcul divisé par 10.
        const int maxDimension = 1200;
        if (originalPhoto.width > maxDimension || originalPhoto.height > maxDimension) {
          if (originalPhoto.width > originalPhoto.height) {
            originalPhoto = img.copyResize(originalPhoto, width: maxDimension);
          } else {
            originalPhoto = img.copyResize(originalPhoto, height: maxDimension);
          }
        }

        // Décodage du cadre
        img.Image? frameImage = img.decodePng(frameBytes);
        if (frameImage == null) return false;

        // Redimensionner le cadre pour qu'il s'adapte à la NOUVELLE petite taille de la photo
        img.Image resizedFrame = img.copyResize(
          frameImage,
          width: originalPhoto.width,
          height: originalPhoto.height,
        );

        // Fusion super rapide (beaucoup moins de pixels à superposer)
        img.compositeImage(originalPhoto, resizedFrame);

        // 🔥 OPTIMISATION 4 : Encodage JPG qualité 80 (parfait pour mobile, hyper léger)
        final File finalFile = File(finalPath);
        await finalFile.writeAsBytes(img.encodeJpg(originalPhoto, quality: 80));

        return true;
      } catch (e) {
        return false;
      }
    });

    // 5. Fallback en cas de crash de traitement
    if (!success) {
      await originalFile.copy(finalPath);
    }

    return finalPath;
  }

  // --- Génération de chemin inchangée ---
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
