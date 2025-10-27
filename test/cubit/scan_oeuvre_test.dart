import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/repository/oeuvre_repository.dart';
import 'package:visite_musee/presentation/cubit/scanMusee/scan_cubit.dart';

import '../domain/repository/repository_oeuvre_test.mocks.dart';

@GenerateMocks([OeuvreRepository, Oeuvre])
void main() {
  late MockOeuvreRepository mockOeuvreRepository;
  late MockOeuvre mockOeuvre;

  setUp(() async {
    mockOeuvreRepository = MockOeuvreRepository();
    mockOeuvre = MockOeuvre();
  });

  blocTest<ScanCubit,ScanState>(
    "L'état initial retourne à",
    build: () =>
        ScanCubit(oeuvre: mockOeuvre, repository: mockOeuvreRepository),
    expect: () => <Oeuvre>[],
  );

  blocTest<ScanCubit,ScanState>(
    "Retourne l'état de chargement et trouvé",
    build: () {
      when(
        mockOeuvreRepository.retrouverUneOeuvre('1'),
      ).thenAnswer((_) async => mockOeuvre);

      return ScanCubit(
        oeuvre: mockOeuvre,
        repository: mockOeuvreRepository,
      );
    },
    act: (ScanCubit cubit) {
      return cubit.oeuvreTrouvee('1');
    },
    expect: () => [
      isA<ScanChargement>(),
      isA<ScanTrouve>(),
    ],
  );

  blocTest<ScanCubit,ScanState>(
    'Retourne les états chargement et chargée avec une oeuvre trouvée',
    build: () {
      when(
        mockOeuvreRepository.retrouverUneOeuvre('1'),
      ).thenAnswer((_) async => mockOeuvre);

      return ScanCubit(
        oeuvre: mockOeuvre,
        repository: mockOeuvreRepository,
      );
    },
    act: (ScanCubit cubit) {
      return cubit.oeuvreTrouvee('1');
    },
    expect: () => [
      ScanChargement(),
      ScanTrouve(mockOeuvre),
    ],
  );

  blocTest<ScanCubit,ScanState>(
    "Retourne null quand il ne trouve pas l'id de l'oeuvre",
    build: () {
      when(mockOeuvreRepository.retrouverUneOeuvre('34'))
          .thenThrow(Exception());
      return ScanCubit(
        oeuvre: mockOeuvre,
        repository: mockOeuvreRepository,
      );
    },
    act: (ScanCubit cubit) => cubit.oeuvreTrouvee('1'),
    expect: () => [
      isA<ScanChargement>(),
      isA<ScanErreur>(),
    ],
  );
}
