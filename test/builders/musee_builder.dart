import 'package:visite_musee/domain/models/contenu_langue.dart';
import 'package:visite_musee/domain/models/decoupe.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/salle.dart';

import 'contenu_langue_builder.dart';
import 'default_builder.dart';

class MuseeBuilder extends DefaultBuilder<Musee> {
  @override
  Musee build({
    final String nom = 'Museum of Modern Art',
    final String couleur = '#FF0000',
    final String logo = 'logo.png',
    final String imageDemarrage = 'imageDemarrage.png',
    final List<Decoupe> decoupes = const <Decoupe>[],
    final List<Salle> salles = const <Salle>[],
    final ContenuLangue? contenuFr,
    final String creditsPhoto = 'Crédits Photographiques',
    final String versionPublication = 'v1',
    final String urlAvatar = 'avatar.png',
    final String nomAvatar = 'Zarafa',
    final String imageVisiteLibre = 'imageVisiteLibre.png',
  }) =>
      Musee(
        nom: nom,
        logo: logo,
        urlAvatar: urlAvatar,
        nomAvatar: nomAvatar,
        imageDemarrage: imageDemarrage,
        decoupes: decoupes,
        salles: salles,
        contenuFr: contenuFr ?? ContenuLangueBuilder().build(),
        imageVisiteLibre: imageVisiteLibre,
        creditsPhoto: creditsPhoto,
        versionPublication: versionPublication,
      );

  @override
  List<Musee> buildMany(final int count) {
    final List<Musee> musees = <Musee>[];
    for (int i = 0; i < count; i++) {
      musees.add(build());
    }
    return musees;
  }
}
