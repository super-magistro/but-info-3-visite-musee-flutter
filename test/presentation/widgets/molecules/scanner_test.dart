import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/repository/indice_repository.dart';
import 'package:visite_musee/domain/repository/parcoursScenarises_repository.dart';
import 'package:visite_musee/domain/repository/parcours_repository.dart';
import 'package:visite_musee/domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import 'package:visite_musee/presentation/cubit/app/app_cubit.dart';
import 'package:visite_musee/presentation/cubit/app/app_state.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/indice/indice_cubit.dart';
import 'package:visite_musee/presentation/cubit/indice/indice_state.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/pages/page_oeuvre_conversation.dart';
import 'package:visite_musee/presentation/widgets/molecules/scanner.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/routes/app_router.dart';

import '../../../builders/oeuvre_builder.dart';
import '../../../builders/oeuvre_parcours_builder.dart';
import '../../../builders/parcours_builder.dart';

class MockParcoursCubit extends Mock implements ParcoursCubit {}
class MockParcoursRepository extends Mock implements ParcoursRepository {}
class MockParcoursScenarisesRepository extends Mock implements ParcoursScenarisesRepository {}
class MockNavigatorObserver extends Mock implements NavigatorObserver {}
class MockIndiceCubit extends Mock implements IndiceCubit {}
class MockAppCubit extends Mock implements AppCubit {}
class MockPublicationCubit extends Mock implements PublicationCubit {}
class MockIndiceRepository extends Mock implements IndiceRepository {}

class FakeRoute extends Fake implements Route<dynamic> {}
class FakeBuildContext extends Fake implements BuildContext {}
class FakeGlobalKey extends Fake implements GlobalKey {}

void main() {
  dotenv.testLoad(fileInput: 'COULEUR_MUSEE="#D86018"');

  late MockNavigatorObserver mockObserver;
  late MockIndiceCubit mockIndiceCubit;
  late MockAppCubit mockAppCubit;
  late MockPublicationCubit mockPublicationCubit;
  late MockIndiceRepository mockIndiceRepository;

  late MockParcoursCubit mockParcoursCubit;

  final String vraieImagePourLeTest = '0b992a24c22a642789d307bc7c3ca705.png';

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

  final fakeInfos = InfosCarteParcours(
    id: 1,
    titre: 'Parcours Test',
    descriptionCourte: 'Description courte',
    descriptionLongue: 'Ceci est la mission secrète !',
    imagePath: vraieImagePourLeTest,
    nombreEtapesOuOeuvres: 5,
  );

  setUpAll(() {
    registerFallbackValue(FakeRoute());
    registerFallbackValue(FakeBuildContext());
    registerFallbackValue(FakeGlobalKey());

    final getIt = GetIt.instance;
    mockPublicationCubit = MockPublicationCubit();
    mockIndiceRepository = MockIndiceRepository();

    if (!getIt.isRegistered<PublicationCubit>()) {
      getIt.registerSingleton<PublicationCubit>(mockPublicationCubit);
    }
    if (!getIt.isRegistered<IndiceRepository>()) {
      getIt.registerSingleton<IndiceRepository>(mockIndiceRepository);
    }
  });

  setUp(() {
    mockObserver = MockNavigatorObserver();
    mockIndiceCubit = MockIndiceCubit();
    mockAppCubit = MockAppCubit();
    mockParcoursCubit = MockParcoursCubit();

    final etatInitial = ParcoursEnCoursState(fakeParcours, 0, [], {});

    when(() => mockParcoursCubit.state).thenReturn(etatInitial);
    when(() => mockParcoursCubit.stream).thenAnswer((_) => Stream.value(etatInitial));
    when(() => mockParcoursCubit.getConversation()).thenReturn([]);
    // IMPORTANT : On dit au mock que l'oeuvre actuelle n'est PLUS la première pour pouvoir tester l'étape 3 (celle sans calque)
    when(() => mockParcoursCubit.getOeuvreActuelle()).thenReturn(fakeParcours.listeOeuvres[1].oeuvre);
    when(() => mockParcoursCubit.allerOeuvreSuivante()).thenReturn(null);
    when(() => mockAppCubit.state).thenReturn(AppState(tutoAuProgrammeFini: true));
    when(() => mockAppCubit.stream).thenAnswer((_) => Stream.value(AppState(tutoAuProgrammeFini: true)));

    final emptyConversationCubit = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: [],
      avatarParDefaut: '',
    );
    when(() => mockAppCubit.getTutoAuProgrammeConversation(any(), any()))
        .thenReturn(Conversation(conversationCubit: emptyConversationCubit, scrollable: false));

    when(() => mockIndiceCubit.state).thenReturn(IndiceState(estInitialise: true, listeIndices: {}, nbIndices: 0, dernierIndiceDecouvert: null));
    when(() => mockIndiceCubit.stream).thenAnswer((_) => const Stream.empty());

    when(() => mockPublicationCubit.musee).thenReturn(null);
    when(() => mockIndiceRepository.loadIndicesForParcours(any())).thenAnswer((_) async => []);
  });

  group('Flux "Passer l\'oeuvre"', () {

    testWidgets('1. Scanner : Clic sur "Impossible de scanner" redirige vers la page info', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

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

    testWidgets('2. "Passer l\'oeuvre" déclenche allerOeuvreSuivante et charge la conversation SANS calque (Etape 3)', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ResponsiveSizer(
          builder: (context, orientation, screenType) {
            return MultiBlocProvider(
              providers: [
                BlocProvider<ParcoursCubit>.value(value: mockParcoursCubit), // <-- Utilise le Mock Sécurisé
                BlocProvider<IndiceCubit>.value(value: mockIndiceCubit),
                BlocProvider<AppCubit>.value(value: mockAppCubit),
              ],
              child: MaterialApp(
                navigatorObservers: [mockObserver],
                onGenerateRoute: (settings) {
                  if (settings.name == '/page_oeuvre_conversation') {
                    final args = settings.arguments as PageDetailParcoursArguments;
                    return MaterialPageRoute(
                      builder: (context) => PageOeuvreConversation(
                        infos: args.infos,
                        isParcoursScenarise: args.isParcoursScenarise ?? false,
                      ),
                    );
                  }
                  return null;
                },
                home: Scaffold(
                  body: Builder(
                    builder: (context) {
                      return ElevatedButton(
                        onPressed: () {
                          context.read<ParcoursCubit>().allerOeuvreSuivante();
                          Navigator.pushNamed(
                            context,
                            '/page_oeuvre_conversation',
                            arguments: PageDetailParcoursArguments(
                              fakeInfos,
                              false,
                              true,
                            ),
                          );
                        },
                        child: const Text("Passer l'oeuvre"),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      );

      await tester.tap(find.text("Passer l'oeuvre"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));

      verify(() => mockParcoursCubit.allerOeuvreSuivante()).called(1);
      verify(() => mockObserver.didPush(any(), any())).called(greaterThan(0));

      expect(find.byType(PageOeuvreConversation), findsOneWidget);
      expect(find.text("Nouvelle énigme !"), findsNothing, reason: "L'étape 2 (calque) ne doit pas s'afficher");
      expect(find.text("Description courte"), findsNothing, reason: "L'étape 1 (calque) ne doit pas s'afficher");

      expect(find.byType(Conversation), findsOneWidget);
    });

  });
}