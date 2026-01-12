import 'dart:ffi';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:visite_musee/utils/file_system_interface.dart';

class GalleryService {
  GalleryService(this._fileSystem);

  final FileSystemInterface _fileSystem;

  static const List<String> _extensionsImages = <String>[
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
  ];

  get ExternalPath => null;

  void test(final String racinePath) async {
    if (!_fileSystem.exists(racinePath)) {
      _fileSystem.createDirectory(racinePath);
    }
  }

  Future<List<String>> recupererPhotos(final String racinePath) async {
    final directory = Directory(racinePath);
    final bool exist = await directory.exists();

    if (!exist) {
      print('Le dossier semble inexistant pour Dart.');
      try {
        final list = directory.listSync();
        print('Succès forcé : ${list.length} fichiers trouvés');
      } catch (e) {
        throw DossierIntrouvableException("Inaccessible ou inexistant : $racinePath");
      }
    }

    try {
      final List<String> tousLesFichiers = await _fileSystem.listerFichiers(
        racinePath,
        recursive: true,
      );

      final List<String> photos = tousLesFichiers.where((final String chemin) {
        final String extension = p.extension(chemin).toLowerCase();
        return _extensionsImages.contains(extension);
      }).toList();

      return photos;
    } catch (e) {
      print('Erreur lors de la récupération des photos : $e');
      return <String>[];
    }
  }

  Future<Map<String, List<String>>> recupererPhotosParAlbum(
      final String racinePath) async {
    final List<String> toutesLesPhotos = await recupererPhotos(racinePath);
    final Map<String, List<String>> albums = <String, List<String>>{};

    for (final String photoPath in toutesLesPhotos) {
      final String nomDossier = p.basename(p.dirname(photoPath));

      if (!albums.containsKey(nomDossier)) {
        albums[nomDossier] = <String>[];
      }
      albums[nomDossier]!.add(photoPath);
    }

    return albums;
  }
}

class DossierIntrouvableException implements Exception {
  final String message;
  DossierIntrouvableException(this.message);
}
