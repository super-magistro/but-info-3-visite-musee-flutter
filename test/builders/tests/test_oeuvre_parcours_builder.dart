import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';

import '../oeuvre_parcours_builder.dart';

void main() {
  test("OeuvreParcours builder avec des valeurs cutsom ok ✅", () {
    // Given
    final OeuvreParcoursBuilder oeuvreParcoursBuilder = OeuvreParcoursBuilder();

    // When
    final OeuvreParcours oeuvreParcours = oeuvreParcoursBuilder.build(
      oeuvreId: '3',
      position: 1,
    );

    // Then
    expect(oeuvreParcours.oeuvreId, '3');
    expect(oeuvreParcours.position, 1);
  });

  test("OeuvreParcours builder many ok ✅", () {
    // Given
    final OeuvreParcoursBuilder oeuvreParcoursBuilder = OeuvreParcoursBuilder();

    // When
    final List<OeuvreParcours> oeuvreParcours =
        oeuvreParcoursBuilder.buildMany(3);

    // Then
    expect(oeuvreParcours.length, 3);
  });
}
