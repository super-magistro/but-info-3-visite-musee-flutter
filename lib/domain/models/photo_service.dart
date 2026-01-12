import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class PhotoService {
  static Future<String> generateFilePath({
    required String nomParcours,
    required String nomMusee,
  }) async {
    final directory = await getApplicationDocumentsDirectory();

    // RG1: Dossier nommé nomParcours-nomMusée
    final folderName = '$nomParcours-$nomMusee';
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

    // Ajout d'un timestamp pour éviter les doublons si plusieurs photos sont prises le même jour
    final fileName = '$dateStr-$nomParcours-$nomMusee-${now.millisecond}.jpg';

    return path.join(folderPath, fileName);
  }
}