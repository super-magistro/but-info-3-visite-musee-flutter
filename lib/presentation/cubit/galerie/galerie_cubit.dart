import 'dart:io';

import 'package:external_path/external_path.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:visite_musee/presentation/cubit/galerie/galerie_state.dart';
import 'package:visite_musee/utils/gallery_service.dart';

class GalerieCubit extends Cubit<GalerieState> {
  GalerieCubit({
    required GalleryService galleryService,
  })  : _galleryService = galleryService,
        super(const GalerieInitial());

  final GalleryService _galleryService;

  Future<void> chargerGalerie() async {
    final path;

    if (Platform.isAndroid) {
      path = await ExternalPath.getExternalStoragePublicDirectory(
          ExternalPath.DIRECTORY_PICTURES + '/Visite Musée');
    } else {
      // path = (await getApplicationDocumentsDirectory()).path+'/Visite Musée';
      final directory = await getApplicationDocumentsDirectory();
      path = directory.path;
      print("path : $path");
    }

    try {
      emit(const GalerieChargement());

      await demanderPermissions();

      final List<String> images = await _galleryService.recupererPhotos(path);

      if (isClosed) return;

      final albums = grouperParAlbum(images);

      emit(GalerieChargee(albums: albums));
    } on DossierIntrouvableException {
      emit(GalerieDossierInexistant(path));
    } catch (e) {
      if (isClosed) return;
      emit(GalerieErreur('Impossible de charger la galerie : $e'));
    }
  }

  Map<String, List<String>> grouperParAlbum(List<String> chemins) {
    final Map<String, List<String>> albums = {};

    for (final chemin in chemins) {
      final file = File(chemin);
      final String nomAlbum = file.parent.path.split('/').last;

      if (!albums.containsKey(nomAlbum)) {
        albums[nomAlbum] = [];
      }
      albums[nomAlbum]!.add(chemin);
    }
    return albums;
  }

  Future<void> demanderPermissions() async {
    if (Platform.isAndroid) {
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        await Permission.storage.request();
      }

      if (await Permission.manageExternalStorage.isDenied) {
        await Permission.manageExternalStorage.request();
      }
    } else if (Platform.isIOS) {
      // Sur iOS, il faut demander l'accès aux Photos ET à la médiathèque
      await [
        Permission.photos,
        Permission.mediaLibrary,
        Permission.storage, // Parfois nécessaire selon les versions
      ].request();
    }
  }
}
