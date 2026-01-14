import 'dart:io';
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
    bool shouldMirror = false,
  }) async {

    final String finalPath = await _generateFilePath(
        nomParcours: nomParcours,
        nomMusee: nomMusee
    );

    final bytes = await originalFile.readAsBytes();
    img.Image? originalPhoto = img.decodeImage(bytes);

    if (originalPhoto != null) {
      originalPhoto = img.bakeOrientation(originalPhoto);

      if (shouldMirror) {
        originalPhoto = img.flip(originalPhoto, direction: img.FlipDirection.horizontal);
      }

      if (frameAssetPath != null) {
        final ByteData assetData = await rootBundle.load(frameAssetPath);
        final Uint8List assetBytes = assetData.buffer.asUint8List();
        img.Image? frameImage = img.decodeImage(assetBytes);

        if (frameImage != null) {
          img.Image resizedFrame = img.copyResize(
            frameImage,
            width: originalPhoto.width,
            height: originalPhoto.height,
          );
          img.compositeImage(originalPhoto, resizedFrame);
        }
      }

      final File finalFile = File(finalPath);
      await finalFile.writeAsBytes(img.encodeJpg(originalPhoto, quality: 90));
      return finalPath;

    } else {
      await originalFile.copy(finalPath);
      return finalPath;
    }
  }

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