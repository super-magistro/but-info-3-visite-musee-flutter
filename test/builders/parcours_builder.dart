import 'package:visite_musee/domain/models/image_principale.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/domain/models/parcours.dart';

import 'default_builder.dart';
import 'oeuvre_builder.dart';
import 'oeuvre_parcours_builder.dart';

class ParcoursBuilder extends DefaultBuilder<Parcours> {
  final OeuvreParcoursBuilder oeuvreParcoursBuilder = OeuvreParcoursBuilder();

  @override
  Parcours build({
    final List<Oeuvre>? oeuvres,
    final List<OeuvreParcours>? oeuvreParcours,
    final String id = '1',
    final String duree = '3',
    final String titre = 'Parcours des oeuvres célèbres',
    final String description =
        'Découvrez les oeuvres les plus célèbres du musée',
    final String descriptionCourte = 'Parcours des oeuvres célèbres',
    final ImagePrincipale image = const ImagePrincipale(
      nom: '5ee745d4399ba.jpg',
      auteur: 'Botticelli',
    ),
    final String idParcoursSuggere = '',
  }) =>
      Parcours(
        id: id,
        duree: duree,
        titre: titre,
        descriptionCourte: descriptionCourte,
        description: description,
        image: image.nom,
        oeuvres: oeuvreParcours ??
            (oeuvres == null
                ? oeuvreParcoursBuilder.buildAll(OeuvreBuilder().buildMany(4))
                : oeuvreParcoursBuilder.buildAll(oeuvres)),
        idParcoursSuggere: idParcoursSuggere,
      );

  @override
  List<Parcours> buildMany(final int count) {
    final List<Parcours> parcours = <Parcours>[];
    for (int i = 0; i < count; i++) {
      parcours.add(
        build(
          id: i.toString(),
        ),
      );
    }
    return parcours;
  }
}
