import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/domain/models/musee.dart';

import '../musee_builder.dart';

void main() {
  test('Musee builder avec des valeurs cutsom ok ✅', () {
    // Given
    final MuseeBuilder museeBuilder = MuseeBuilder();

    // When
    final Musee musee = museeBuilder.build(
      nom: 'nom',
      logo: 'logo',
      imageDemarrage: 'imageDemarrage',
    );

    // Then
    expect(musee.nom, 'nom');
    expect(musee.logo, 'logo');
    expect(musee.imageDemarrage, 'imageDemarrage');
  });

  test('Musee builder many ok ✅', () {
    // Given
    final MuseeBuilder museeBuilder = MuseeBuilder();

    // When
    final List<Musee> musees = museeBuilder.buildMany(3);

    // Then
    expect(musees.length, 3);
  });
}
