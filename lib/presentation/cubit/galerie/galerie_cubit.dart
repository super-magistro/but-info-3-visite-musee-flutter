import 'dart:io';

import 'package:external_path/external_path.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/galerie/galerie_state.dart';
import 'package:visite_musee/utils/gallery_service.dart';
import 'package:permission_handler/permission_handler.dart';

class GalerieCubit extends Cubit<GalerieState> {
  GalerieCubit({
    required GalleryService galleryService,
  })  : _galleryService = galleryService,
        super(const GalerieInitial());

  final GalleryService _galleryService;

  Future<void> chargerGalerie({required String cheminDossier}) async {
    try {
      emit(const GalerieChargement());

      await demanderPermissions();

      final List<String> images =
          await _galleryService.recupererPhotos(cheminDossier);

      final List<String> imagesTriees = images.reversed.toList();

      if (isClosed) return;

      final albums = grouperParAlbum(images);
      emit(GalerieChargee(albums: albums));
    } on DossierIntrouvableException {
      emit(GalerieDossierInexistant(cheminDossier));
    } catch (e) {
      if (isClosed) return;
      emit(GalerieErreur('Impossible de charger la galerie : $e'));
    }
  }

  Future<void> chargerDepuisAndroid() async {
    final path = await ExternalPath.getExternalStoragePublicDirectory(ExternalPath.DIRECTORY_DOCUMENTS+'/Musee');
    print('Chemin cible : $path');

    await chargerGalerie(cheminDossier: path);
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
    }
  }
}
