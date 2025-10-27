import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';

import '../contenu_langue_builder.dart';
import '../oeuvre_builder.dart';
import '../parcours_builder.dart';

void main() {
  test('Contenu Langue builder avec des valeurs custom ok ✅', () {
    // Given
    final Oeuvre oeuvre = OeuvreBuilder().build(
      nom: 'Oeuvre 1',
    );
    final parcours = ParcoursBuilder().build(
      titre: 'Parcours 1',
      oeuvres: [
        oeuvre,
      ],
    );
    final contenuLangue = ContenuLangueBuilder().build(
      oeuvres: [
        oeuvre,
      ],
      parcours: [parcours],
      parcoursMoment: parcours,
    );

    // Then
    expect(contenuLangue.oeuvres.length, 1);
    expect(contenuLangue.oeuvres.first.nom, 'Oeuvre 1');
    expect(contenuLangue.parcours.length, 1);
    expect(contenuLangue.parcours.first.titre, 'Parcours 1');
    expect(contenuLangue.parcoursMoment.titre, 'Parcours 1');
  });

  test('Contenu Langue builder many ok ✅', () {
    // Given
    final contenuLangues = ContenuLangueBuilder().buildMany(3);

    // Then
    expect(contenuLangues.length, 3);
  });
}
