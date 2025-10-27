import 'package:visite_musee/domain/models/anecdotes.dart';
import 'package:visite_musee/domain/models/audio.dart';
import 'package:visite_musee/domain/models/image_focus.dart';
import 'package:visite_musee/domain/models/image_principale.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';

import 'default_builder.dart';

class OeuvreBuilder extends DefaultBuilder<Oeuvre> {
  @override
  Oeuvre build({
    final ImagePrincipale imagePrincipale = const ImagePrincipale(
      nom: '5ee745d4399ba.jpg',
      auteur: 'Léonard de Vinci',
    ),
    final String salleId = '1',
    final List<Audio> audios = const <Audio>[],
    final String localisation = 'Allez à la salle 1',
    final String nom = 'La Joconde',
    final String description =
        "La Joconde est un tableau de l'artiste Léonard de Vinci, réalisé entre 1503 et 1506, qui représente un portrait mi-corps, probablement celui de la florentine Lisa Gherardini, épouse de Francesco del Giocondo. Il est exposé au musée du Louvre à Paris.",
    final ImageDeBase imageDeBase =
        const ImageDeBase(nom: '5ee745d4399ba.jpg', auteur: 'Léonard de Vinci'),
    final List<Anecdotes> anecdotesHorsParcours = const <Anecdotes>[],
    final String id = '0',
  }) =>
      Oeuvre(
        imagePrincipale: imagePrincipale,
        salleId: salleId,
        audios: audios,
        localisation: localisation,
        nom: nom,
        description: description,
        imageDeBase: imageDeBase,
        anecdotesHorsParcours: anecdotesHorsParcours,
        id: id,
      );

  @override
  List<Oeuvre> buildMany(final int count) {
    final List<Oeuvre> oeuvres = <Oeuvre>[];
    for (int i = 0; i < count; i++) {
      oeuvres.add(build(id: i.toString()));
    }
    return oeuvres;
  }
}
