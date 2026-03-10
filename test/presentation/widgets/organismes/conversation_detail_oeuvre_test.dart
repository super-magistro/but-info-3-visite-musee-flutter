import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/widgets/organismes/conversation_detail_oeuvre_parcours.dart';
import 'package:visite_musee/textes/textes_messages_anecdote.dart';

import '../../../builders/musee_builder.dart';
import '../../../builders/oeuvre_builder.dart';
import '../../../builders/oeuvre_parcours_builder.dart';

// --- MOCKS ---
class MockParcoursCubit extends Mock implements ParcoursCubit {}
class MockPublicationCubit extends Mock implements PublicationCubit {}
class MockParcours extends Mock implements Parcours {}

void main() {
  dotenv.testLoad(fileInput: 'COULEUR_MUSEE="#D86018"\nCOULEUR_PRINCIPALE="#000000"');

  late MockParcoursCubit mockParcoursCubit;
  late MockPublicationCubit mockPublicationCubit;
  late StreamController<ParcoursState> parcoursStateController;

  final fausseOeuvre = OeuvreBuilder().build(id: '1', nom: 'Oeuvre Test');

  final fauxOeuvreParcours = [
    OeuvreParcoursBuilder().build(
      oeuvreId: '1',
      position: 0,
      oeuvre: fausseOeuvre,
    ),
    OeuvreParcoursBuilder().build(
      oeuvreId: '2',
      position: 1,
      oeuvre: OeuvreBuilder().build(id: '2', nom: 'Oeuvre 2'),
    ),
  ];

  final fauxParcoursScenarise = MockParcours();

  setUpAll(() {
    final getIt = GetIt.instance;
    mockPublicationCubit = MockPublicationCubit();

    if (!getIt.isRegistered<PublicationCubit>()) {
      getIt.registerSingleton<PublicationCubit>(mockPublicationCubit);
    }

    when(() => fauxParcoursScenarise.isScenarise).thenReturn(true);
    when(() => fauxParcoursScenarise.listeOeuvres).thenReturn(fauxOeuvreParcours);
    when(() => fauxParcoursScenarise.idSuggere).thenReturn('');
  });

  setUp(() {
    mockParcoursCubit = MockParcoursCubit();
    parcoursStateController = StreamController<ParcoursState>.broadcast();

    // On utilise votre MuseeBuilder sans modification
    when(() => mockPublicationCubit.musee).thenReturn(MuseeBuilder().build());
  });

  tearDown(() {
    parcoursStateController.close();
  });

  Widget createWidgetUnderTest() {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<ParcoursCubit>.value(value: mockParcoursCubit),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ConversationDetailOeuvreParcours(
                oeuvre: fausseOeuvre,
              ),
            ),
          ),
        );
      },
    );
  }

  testWidgets('Parcours scénarisé : Le bouton "Passer l\'oeuvre" devient "Faire le quiz"', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Toutes les erreurs relatives au crash de décodage d'image sont ignorées car pas utiles dans ce contexte
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.library == 'image resource service') {
        return; // On ignore
      }
      FlutterError.presentError(details);
    };

    final etatInitial = ParcoursEnCoursState(fauxParcoursScenarise, 0, [], {});

    when(() => mockParcoursCubit.state).thenReturn(etatInitial);
    when(() => mockParcoursCubit.stream).thenAnswer((_) => parcoursStateController.stream);

    when(() => mockParcoursCubit.aLuAuMoinsUneAnecdote()).thenReturn(false);
    when(() => mockParcoursCubit.marquerAnecdoteCommeLue()).thenAnswer((_) {});

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump(const Duration(seconds: 3));

    expect(find.text(TextesMessagesAnecdote.obtenirMessagePasserOeuvre()), findsOneWidget);
    expect(find.text(TextesMessagesAnecdote.obtenirMessageFaireLeQuiz()), findsNothing);

    final boutonLireAnecdote = find.text(TextesMessagesAnecdote.obtenirMessageProchaineAnecdote());

    await tester.ensureVisible(boutonLireAnecdote);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(boutonLireAnecdote, warnIfMissed: false);
    await tester.pump();

    verify(() => mockParcoursCubit.marquerAnecdoteCommeLue()).called(1);

    when(() => mockParcoursCubit.aLuAuMoinsUneAnecdote()).thenReturn(true);
    final etatMisAJour = ParcoursEnCoursState(fauxParcoursScenarise, 0, [], {1: true});
    when(() => mockParcoursCubit.state).thenReturn(etatMisAJour);

    parcoursStateController.add(etatMisAJour);

    await tester.pump(const Duration(seconds: 5));

    expect(find.text(TextesMessagesAnecdote.obtenirMessagePasserOeuvre()), findsNothing);
    expect(find.text(TextesMessagesAnecdote.obtenirMessageFaireLeQuiz()), findsOneWidget);
  });
}