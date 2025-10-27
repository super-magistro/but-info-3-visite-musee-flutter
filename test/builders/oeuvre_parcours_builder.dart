import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/domain/models/oeuvre_personnalisee.dart';

import 'anecdotes_builder.dart';
import 'default_builder.dart';
import 'oeuvre_builder.dart';

class OeuvreParcoursBuilder extends DefaultBuilder<OeuvreParcours> {
  final AnecdotesBuilder anecdotesBuilder = AnecdotesBuilder();

  @override
  OeuvreParcours build({
    final String oeuvreId = '1',
    final Oeuvre? oeuvre,
    final int position = 1,
    final OeuvrePersonnalisee? personnalisation,
  }) =>
      OeuvreParcours(
        oeuvre: oeuvre ?? OeuvreBuilder().build(),
        oeuvreId: oeuvreId,
        position: position,
        personnalisation: personnalisation ??
            OeuvrePersonnalisee(
              localisation: 'En haut',
              imageLocalisation: 'abcde.jpg',
              anecdotes: anecdotesBuilder.buildMany(3),
            ),
      );

  List<OeuvreParcours> buildAll(final List<Oeuvre> oeuvres) => oeuvres
      .map(
        (final Oeuvre oeuvre) => build(oeuvreId: oeuvre.id!),
      )
      .toList();

  @override
  List<OeuvreParcours> buildMany(final int count) {
    final List<OeuvreParcours> oeuvreParcours = <OeuvreParcours>[];
    for (int i = 0; i < count; i++) {
      oeuvreParcours.add(build(oeuvreId: i.toString()));
    }
    return oeuvreParcours;
  }
}
