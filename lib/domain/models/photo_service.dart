import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class PhotoService {
  static Future<String> generateFilePath({
    required String nomParcours,
    required String nomMusee,
  }) async {
    // On nettoie les noms pour éviter les caractères interdits dans les dossiers
    final String parcoursSafe = nomParcours.replaceAll(RegExp(r'[^a-zA-Z0-9\-_]'), '_');
    final String museeSafe = nomMusee.replaceAll(RegExp(r'[^a-zA-Z0-9\-_]'), '_');

    // Récupération du dossier local de l'app (Documents)
    final directory = await getApplicationDocumentsDirectory();

    // RG1: Dossier nommé nomParcours-nomMusée
    final folderName = '$parcoursSafe-$museeSafe';
    final folderPath = path.join(directory.path, folderName);

    // Créer le dossier s'il n'existe pas
    final savedDir = Directory(folderPath);
    if (!await savedDir.exists()) {
      await savedDir.create(recursive: true);
    }

    // RG2: Nom fichier dd-mm-yyyy-nomParcours-nomMusée
    final now = DateTime.now();
    final formatter = DateFormat('dd-MM-yyyy');
    final dateStr = formatter.format(now);

    final fileName = '$dateStr-$parcoursSafe-$museeSafe.jpg';

    return path.join(folderPath, fileName);
  }
}