import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // ✅ AJOUT
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/repository/parcoursScenarises_repository.dart';
import 'package:visite_musee/domain/repository/parcours_repository.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/widgets/molecules/scanner.dart';

import '../../../builders/oeuvre_builder.dart';
import '../../../builders/oeuvre_parcours_builder.dart';
import '../../../builders/parcours_builder.dart';

class MockParcoursCubit extends Mock implements ParcoursCubit {}
class MockParcoursRepository extends Mock implements ParcoursRepository {}
class MockParcoursScenarisesRepository extends Mock implements ParcoursScenarisesRepository {}
class MockNavigatorObserver extends Mock implements NavigatorObserver {}
class FakeRoute extends Fake implements Route<dynamic> {}
class FakeBuildContext extends Fake implements BuildContext {}

void main() {
  dotenv.testLoad(fileInput: 'COULEUR_MUSEE="#D86018"');

  late MockNavigatorObserver mockObserver;

  final fakeParcours = ParcoursBuilder().build(
    id: '1',
    titre: 'Parcours Test',
    oeuvreParcours: [
      OeuvreParcoursBuilder().build(
        oeuvreId: '1',
        position: 0,
        oeuvre: OeuvreBuilder().build(id: '1', nom: 'Oeuvre 1'),
      ),
      OeuvreParcoursBuilder().build(
        oeuvreId: '2',
        position: 1,
        oeuvre: OeuvreBuilder().build(id: '2', nom: 'Oeuvre 2'),
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(FakeRoute());
    registerFallbackValue(FakeBuildContext());
  });

  setUp(() {
    mockObserver = MockNavigatorObserver();
  });

  group('Flux "Passer l\'oeuvre"', () {
    testWidgets('1. Scanner : Clic sur "Impossible de scanner" redirige vers la page info', (WidgetTester tester) async {

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockParcoursCubit = MockParcoursCubit();

      when(() => mockParcoursCubit.state).thenReturn(
        ParcoursEnCoursState(fakeParcours, 0, [], {}),
      );

      when(() => mockParcoursCubit.stream).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(
        ResponsiveSizer(
          builder: (context, orientation, screenType) {
            return MaterialApp(
              navigatorObservers: [mockObserver],
              routes: {
                '/page_info_oeuvre_dans_parcours': (context) => const Scaffold(body: Text('PAGE INFO OEUVRE')),
              },
              home: BlocProvider<ParcoursCubit>.value(
                value: mockParcoursCubit,
                child: Scanner(),
              ),
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      final boutonFinder = find.text("Impossible de scanner");
      expect(boutonFinder, findsOneWidget);

      await tester.tap(boutonFinder);
      await tester.pumpAndSettle();

      verify(() => mockObserver.didPush(any(), any())).called(greaterThan(0));
      expect(find.text('PAGE INFO OEUVRE'), findsOneWidget);
    });
  });
}