import 'package:visite_musee/domain/models/contenu_langue.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/parcours.dart';

import 'default_builder.dart';
import 'oeuvre_builder.dart';
import 'parcours_builder.dart';

class ContenuLangueBuilder extends DefaultBuilder<ContenuLangue> {
  @override
  ContenuLangue build({
    final List<Oeuvre>? oeuvres,
    final List<Parcours>? parcours,
    final Parcours? parcoursMoment,
  }) =>
      ContenuLangue(
        oeuvres: oeuvres ?? OeuvreBuilder().buildMany(3),
        parcours: parcours ?? ParcoursBuilder().buildMany(3),
        parcoursMoment: parcoursMoment ?? ParcoursBuilder().build(),
        parcoursScenarise: [],
      );

  @override
  List<ContenuLangue> buildMany(final int count) {
    final List<ContenuLangue> contenuLangues = <ContenuLangue>[];
    for (int i = 0; i < count; i++) {
      contenuLangues.add(build());
    }
    return contenuLangues;
  }
}
