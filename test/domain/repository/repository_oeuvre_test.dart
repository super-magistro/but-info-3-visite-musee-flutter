import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/repository/oeuvre_repository.dart';

import 'repository_oeuvre_test.mocks.dart';

@GenerateMocks([OeuvreRepository, Oeuvre])
void main() {
  late MockOeuvreRepository mockOeuvreRepository;
  setUp(() {
    mockOeuvreRepository = MockOeuvreRepository();
  });

  test(
    "On recupère le modèle d'oeuvre du fichier json ",
    () async {

      final mockOeuvre = MockOeuvre();
      final Oeuvre oeuvreReponse;
      final String idOeuvre;

      when(mockOeuvreRepository.retrouverUneOeuvre('1'))
          .thenAnswer((_) async => mockOeuvre);

      oeuvreReponse = await mockOeuvreRepository.retrouverUneOeuvre('1');

      when(oeuvreReponse.id).thenReturn('1');

      idOeuvre = oeuvreReponse.id!;


      expect(oeuvreReponse, isA<Oeuvre>());
      expect(idOeuvre, '1');

    },
  );
}
