import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/repository/indice_repository.dart';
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
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../../builders/oeuvre_builder.dart';
import '../../../builders/oeuvre_parcours_builder.dart';
import '../../../builders/parcours_builder.dart';

class MockParcoursCubit extends Mock implements ParcoursCubit {}
class MockIndiceCubit extends Mock implements IndiceCubit {}
class MockAppCubit extends Mock implements AppCubit {}
class MockPublicationCubit extends Mock implements PublicationCubit {}
class MockIndiceRepository extends Mock implements IndiceRepository {}

class FakeBuildContext extends Fake implements BuildContext {}
class FakeGlobalKey extends Fake implements GlobalKey {}

void main() {
  dotenv.testLoad(fileInput: 'COULEUR_MUSEE="#D86018"');

  late MockParcoursCubit mockParcoursCubit;
  late MockIndiceCubit mockIndiceCubit;
  late MockAppCubit mockAppCubit;
  late MockPublicationCubit mockPublicationCubit;
  late MockIndiceRepository mockIndiceRepository;

  final String vraieImagePourLeTest = '0b992a24c22a642789d307bc7c3ca705.png';

  final fakeInfos = InfosCarteParcours(
    id: 1,
    titre: 'Parcours Test',
    descriptionCourte: 'Description courte',
    descriptionLongue: 'Ceci est la mission secrète !',
    imagePath: vraieImagePourLeTest,
    nombreEtapesOuOeuvres: 5,
  );

  setUpAll(() {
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
    mockParcoursCubit = MockParcoursCubit();
    mockIndiceCubit = MockIndiceCubit();
    mockAppCubit = MockAppCubit();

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

    final etatInitial = ParcoursEnCoursState(fakeParcours, 0, [], {});

    when(() => mockParcoursCubit.state).thenReturn(etatInitial);
    when(() => mockParcoursCubit.stream).thenAnswer((_) => Stream.value(etatInitial));

    when(() => mockParcoursCubit.getOeuvreActuelle()).thenReturn(fakeParcours.listeOeuvres[0].oeuvre);
    when(() => mockParcoursCubit.getConversation()).thenReturn([]);

    when(() => mockAppCubit.state).thenReturn(AppState(tutoAuProgrammeFini: true));
    when(() => mockAppCubit.stream).thenAnswer((_) => Stream.value(AppState(tutoAuProgrammeFini: true)));

    final emptyConversationCubit = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: [],
      avatarParDefaut: '',
    );
    when(() => mockAppCubit.getTutoAuProgrammeConversation(any(), any()))
        .thenReturn(Conversation(conversationCubit: emptyConversationCubit, scrollable: false,));

    when(() => mockIndiceCubit.state).thenReturn(IndiceState(estInitialise: true, listeIndices: {}, nbIndices: 0, dernierIndiceDecouvert: null));
    when(() => mockIndiceCubit.stream).thenAnswer((_) => const Stream.empty());

    when(() => mockPublicationCubit.musee).thenReturn(null);
    when(() => mockIndiceRepository.loadIndicesForParcours(any())).thenAnswer((_) async => []);
  });

  Widget createWidgetUnderTest() {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<ParcoursCubit>.value(value: mockParcoursCubit),
            BlocProvider<IndiceCubit>.value(value: mockIndiceCubit),
            BlocProvider<AppCubit>.value(value: mockAppCubit),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: PageOeuvreConversation(
                isParcoursScenarise: true,
                infos: fakeInfos,
              ),
            ),
          ),
        );
      },
    );
  }

  testWidgets("Le calque doit afficher l'étape 1 puis passer à l'étape 2 au clic", (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();    // Enregistre clic donc appel setState
    await tester.pump(const Duration(milliseconds: 8010));

    // --- ÉTAPE 1 ---
    expect(find.text("Description courte"), findsWidgets);
    await tester.tap(find.byType(Calque));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1010));

    // --- ÉTAPE 2 ---
    expect(find.text("Nouvelle énigme !"), findsWidgets);
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is RichText) {
          return widget.text.toPlainText().contains("Ceci est la mission secrète !");
        }
        return false;
      }),
      findsOneWidget,
    );
  });
}