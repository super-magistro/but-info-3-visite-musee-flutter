import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/single_child_widget.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/repository/parcours_repository.dart';
import 'package:visite_musee/domain/repository/publication_repository.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/widgets/molecules/modale_fin_de_parcours.dart';
import 'package:visite_musee/routes/app_router.dart';

import '../builders/musee_builder.dart';
import '../builders/oeuvre_parcours_builder.dart';
import '../builders/parcours_builder.dart';

void main() {
  late final Parcours parcoursSansSuggestion;
  late final Parcours parcoursAvecSuggestion;
  late final Widget widgetSansSuggestion;
  late final Widget widgetAvecSuggestion;
  late final Musee musee;

  setUpAll(() async {
    dotenv.testLoad(fileInput: File('./.env').readAsStringSync());
    TestWidgetsFlutterBinding.ensureInitialized();
    Device.width = 744;
    Device.height = 1133;
    Device.orientation = Orientation.portrait;
    Device.pixelRatio = 2.0;
    Device.aspectRatio = 0.75;
    Device.screenType = ScreenType.tablet;

    final List<OeuvreParcours> oeuvres = OeuvreParcoursBuilder().buildMany(3);
    parcoursSansSuggestion = ParcoursBuilder().build(oeuvreParcours: oeuvres);
    parcoursAvecSuggestion = ParcoursBuilder().build(
      titre: 'Parcours des oeuvres célèbres 2',
      id: '2',
      idParcoursSuggere: '1',
      oeuvreParcours: oeuvres,
    );

    musee = MuseeBuilder().build();

    widgetSansSuggestion = MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<PublicationCubit>(
          create: (final BuildContext context) => PublicationCubit(
            PublicationRepository(),
            musee,
          )..emit(PublicationChargee(musee)),
        ),
        BlocProvider<ParcoursCubit>(
          create: (final _) =>
              ParcoursCubit(parcoursRepository: ParcoursRepository())
                ..emit(
                  ParcoursEnCoursState(
                    parcoursSansSuggestion,
                    0,
                    const <Widget>[],
                    const <int, bool>{},
                  ),
                ),
        ),
      ],
      child: MaterialApp(
        onGenerateRoute: (final RouteSettings settings) {
          if (settings.name == '/page_accueil') {
            return MaterialPageRoute<Widget>(
              builder: (final BuildContext context) => const Scaffold(
                body: Text('Accueil'),
              ),
            );
          }
          if (settings.name == '/page_details_parcours') {
            return MaterialPageRoute<Widget>(
              builder: (final BuildContext context) {
                final ParcoursState state =
                    BlocProvider.of<ParcoursCubit>(context).state;
                return Scaffold(
                  body: Text(
                    'Page de details du parcours ${state.parcours!.titre}',
                  ),
                );
              },
            );
          }
          return null;
        },
        home: Builder(
          builder: (final BuildContext context) {
            // on initialise la modale et on ne la returne pas
            final ModaleFinDeParcours modal = ModaleFinDeParcours(
              nomParcours: parcoursSansSuggestion.titre,
              parcoursSuggere: null,
              context: context,
              changerDeParcours: () {},
            );
            return Column(
              children: <Widget>[
                ElevatedButton(
                  //la modale est donnée affichée par le bouton
                  onPressed: modal.ouvrirModale,
                  child: const Text('Terminer le parcours sans suggestion'),
                ),
              ],
            );
          },
        ),
      ),
    );

    widgetAvecSuggestion = MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<PublicationCubit>(
          create: (final BuildContext context) => PublicationCubit(
            PublicationRepository(),
            musee,
          ),
        ),
        BlocProvider<ParcoursCubit>(
          create: (final _) =>
              ParcoursCubit(parcoursRepository: ParcoursRepository())
                ..emit(
                  ParcoursEnCoursState(
                    parcoursAvecSuggestion,
                    0,
                    const <Widget>[],
                    const <int, bool>{},
                  ),
                ),
        ),
      ],
      child: MaterialApp(
        onGenerateRoute: (final RouteSettings settings) {
          if (settings.name == '/page_accueil') {
            return MaterialPageRoute<Widget>(
              builder: (final BuildContext context) => const Scaffold(
                body: Text('Accueil'),
              ),
            );
          }
          if (settings.name == '/page_details_parcours') {
            return MaterialPageRoute<Widget>(
              builder: (final BuildContext context) {
                final ParcoursState state =
                    BlocProvider.of<ParcoursCubit>(context).state;
                return Scaffold(
                  body: Text(
                    'Page de details du parcours ${state.parcours!.titre}',
                  ),
                );
              },
            );
          }
          return null;
        },
        home: Builder(
          builder: (final BuildContext context) {
            // on initialise la modale et on ne la returne pas
            final ModaleFinDeParcours modal = ModaleFinDeParcours(
              nomParcours: parcoursAvecSuggestion.titre,
              parcoursSuggere: parcoursSansSuggestion,
              context: context,
              changerDeParcours: () async {
                BlocProvider.of<ParcoursCubit>(context).reinitialiserParcours();

                BlocProvider.of<ParcoursCubit>(context).lancerParcours(
                  parcoursAvecSuggestion.idParcoursSuggere,
                  musee,
                );
                await Navigator.of(context).pushNamed(
                  '/page_details_parcours',
                  arguments: PageDetailParcoursArguments(
                    parcoursSansSuggestion,
                    false,
                  ),
                );
              },
            );
            return Column(
              children: <Widget>[
                ElevatedButton(
                  //la modale est donnée affichée par le bouton
                  onPressed: modal.ouvrirModale,
                  child: const Text('Terminer le parcours avec suggestion'),
                ),
              ],
            );
          },
        ),
      ),
    );
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await setUpRepositoryCubit();
  });

  group('Tests de la modale de fin de parcours', () {
    testWidgets("La modale s'affiche", (final WidgetTester tester) async {
      await tester.pumpWidget(widgetSansSuggestion);
      // trouver le bouton pour afficher la modale et cliquer dessus
      final Finder boutonAfficherModaleFinDeParcours = find.widgetWithText(
        ElevatedButton,
        'Terminer le parcours sans suggestion',
      );
      await tester.tap(boutonAfficherModaleFinDeParcours);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      // vérifier que la modale s'est affichée
      final Finder modalText = find.byWidgetPredicate(
        (final Widget widget) =>
            widget is RichText &&
            (widget.text.toPlainText() ==
                "Tu as fini le parcours ${parcoursSansSuggestion.titre}. Tu peux maintenant aller sur la page d'accueil pour découvrir un autre parcours."),
      );
      final Finder boutonVoirParcours =
          find.widgetWithText(TextButton, 'Voir le parcours suggéré');
      expect(boutonVoirParcours, findsNothing);
      expect(modalText, findsOne);

      expect(
        find.byType(AlertDialog),
        findsOneWidget,
        reason: "La modale de fin de parcours ne s'est pas affichée",
      );
    });

    testWidgets('Le bouton rester sur le parcours fonctionne',
        (final WidgetTester tester) async {
      await tester.pumpWidget(widgetSansSuggestion);
      // trouver le bouton pour afficher la modale et cliquer dessus
      final Finder boutonAfficherModaleFinDeParcours = find.widgetWithText(
        ElevatedButton,
        'Terminer le parcours sans suggestion',
      );
      await tester.tap(boutonAfficherModaleFinDeParcours);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      // trouver le bouton pour revenir à l'accueil et cliquer dessus
      final Finder boutonResterSurParcours =
          find.widgetWithText(ElevatedButton, 'Rester sur ce parcours');
      await tester.tap(boutonResterSurParcours);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      // vérifier que l'utilisateur est bien redirigé vers la page d'accueil
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        find.widgetWithText(
          ElevatedButton,
          'Terminer le parcours sans suggestion',
        ),
        findsOneWidget,
      );
    });
    testWidgets(
      "Le bouton revenir à l'accueil fonctionne",
      (final WidgetTester tester) async {
        await tester.pumpWidget(widgetSansSuggestion);
        // trouver le bouton pour afficher la modale et cliquer dessus
        final Finder boutonAfficherModaleFinDeParcours = find.widgetWithText(
          ElevatedButton,
          'Terminer le parcours sans suggestion',
        );
        await tester.tap(boutonAfficherModaleFinDeParcours);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // trouver le bouton pour revenir à l'accueil et cliquer dessus
        final Finder boutonAllerALAccueil =
            find.widgetWithText(ElevatedButton, "Aller à l'accueil");
        await tester.tap(boutonAllerALAccueil);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // vérifier que l'utilisateur est bien redirigé vers la page d'accueil
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Accueil'), findsOneWidget);
      },
    );
    testWidgets(
      'la modale affiche le parcours suggéré quand il y en a un',
      (final WidgetTester tester) async {
        await tester.pumpWidget(widgetAvecSuggestion);
        // trouver le bouton pour afficher la modale et cliquer dessus
        final Finder boutonAfficherModaleFinDeParcours = find.widgetWithText(
          ElevatedButton,
          'Terminer le parcours avec suggestion',
        );
        await tester.tap(boutonAfficherModaleFinDeParcours);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // vérifier que la modale s'est affichée

        final Finder modalText = find.byWidgetPredicate(
          (final Widget widget) =>
              widget is RichText &&
              (widget.text.toPlainText() ==
                  "Tu as fini le parcours ${parcoursAvecSuggestion.titre}. Tu peux maintenant aller sur la page d'accueil pour découvrir un autre parcours. Cependant, je te suggère d'aller jeter un œil au parcours ${parcoursSansSuggestion.titre}."),
        );
        expect(modalText, findsOne);
        expect(
          find.byType(AlertDialog),
          findsOneWidget,
          reason: "La modale de fin de parcours ne s'est pas affichée",
        );
      },
    );

    testWidgets(
      'Le bouton pour aller au parcours suggéré fonctionne',
      (final WidgetTester tester) async {
        await tester.pumpWidget(widgetAvecSuggestion);
        // trouver le bouton pour afficher la modale et cliquer dessus
        final Finder boutonAfficherModaleFinDeParcours = find.widgetWithText(
          ElevatedButton,
          'Terminer le parcours avec suggestion',
        );
        await tester.tap(boutonAfficherModaleFinDeParcours);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // vérifier que la modale s'est affichée

        expect(
          find.byType(AlertDialog),
          findsOneWidget,
          reason: "La modale de fin de parcours ne s'est pas affichée",
        );
        final Finder boutonVoirParcours =
            find.widgetWithText(ElevatedButton, 'Voir le parcours suggéré');
        await tester.tap(boutonVoirParcours);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        expect(
          find.text(
            'Page de details du parcours ${parcoursSansSuggestion.titre}',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
