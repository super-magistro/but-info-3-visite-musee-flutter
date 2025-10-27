import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/repository/publication_repository.dart';

import 'repository_test.mocks.dart';

@GenerateMocks([PublicationRepository, Musee])
void main() {
  late var mockPubRepository = MockPublicationRepository();

  setUp(() {
    mockPubRepository = MockPublicationRepository();
  });

  test('on recupere le modèle de Musee depuis le fichier json', () async {
    final mockMusee = MockMusee();
    final Musee museeResponse;

    when(mockPubRepository.trouverPublication()).thenAnswer(
      (_) async => mockMusee,
    );
    museeResponse = await mockPubRepository.trouverPublication();

    expect(museeResponse, isA<Musee>());
  });
}
