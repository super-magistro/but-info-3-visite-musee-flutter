import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/domain/models/parcours.dart';

import '../parcours_builder.dart';

void main() {
  test("Parcours builder avec des valeurs cutsom ok ✅", () {
    // Given
    final ParcoursBuilder parcoursBuilder = ParcoursBuilder();

    // When
    final Parcours parcours = parcoursBuilder.build(
        id: '3',
        titre: 'Parcours de la Renaissance',
        description: 'Découvrez les oeuvres de la Renaissance',
        duree: '2');

    // Then
    expect(parcours.id, '3');
    expect(parcours.titre, 'Parcours de la Renaissance');
    expect(parcours.description, 'Découvrez les oeuvres de la Renaissance');
    expect(parcours.duree, '2');
  });

  test("Parcours builder many ok ✅", () {
    // Given
    final ParcoursBuilder parcoursBuilder = ParcoursBuilder();

    // When
    final List<Parcours> parcours = parcoursBuilder.buildMany(3);

    // Then
    expect(parcours.length, 3);
  });

  test("Parcours builder oeuvre default value ok ✅", () {
    // Given
    final ParcoursBuilder parcoursBuilder = ParcoursBuilder();

    // When
    final Parcours parcours = parcoursBuilder.build();

    // Then
    expect(parcours.oeuvres, isNotEmpty);
    expect(parcours.oeuvres.first.oeuvre, isNotNull);
    expect(parcours.oeuvres.first.personnalisation.anecdotes, isNotEmpty);
  });
}
