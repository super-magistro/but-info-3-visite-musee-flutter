import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';

import '../oeuvre_builder.dart';

void main() {
  test("Oeuvre builder avec des valeurs cutsom ok ✅", () {
    // Given
    final OeuvreBuilder oeuvreBuilder = OeuvreBuilder();

    // When
    final Oeuvre oeuvre = oeuvreBuilder.build(
      id: '3',
      nom: 'Le Radeau de la Méduse',
      description:
          "Le Radeau de la Méduse est une peinture à l'huile sur toile réalisée par Théodore Géricault entre 1818 et 1819. Elle représente le naufrage de la frégate Méduse en 1816.",
    );

    // Then
    expect(oeuvre.id, '3');
    expect(oeuvre.nom, 'Le Radeau de la Méduse');
    expect(oeuvre.description,
        "Le Radeau de la Méduse est une peinture à l'huile sur toile réalisée par Théodore Géricault entre 1818 et 1819. Elle représente le naufrage de la frégate Méduse en 1816.");
  });

  test("Oeuvre builder many ok ✅", () {
    // Given
    final OeuvreBuilder oeuvreBuilder = OeuvreBuilder();

    // When
    final List<Oeuvre> oeuvres = oeuvreBuilder.buildMany(3);

    // Then
    expect(oeuvres.length, 3);
  });
}
