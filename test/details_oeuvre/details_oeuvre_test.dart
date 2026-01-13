import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visite_musee/domain/repository/parcours_repository.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/pages/pages_info_oeuvre/page_detail_oeuvre.dart';

import '../builders/anecdotes_builder.dart';
import '../builders/oeuvre_builder.dart';
import '../builders/parcours_builder.dart';

void main() {
  setUpAll(() async {
    dotenv.testLoad(fileInput: File('./.env').readAsStringSync());
    TestWidgetsFlutterBinding.ensureInitialized();
    Device.width = 750;
    Device.height = 1112;
    Device.orientation = Orientation.portrait;
    Device.pixelRatio = 2.0;
    Device.aspectRatio = 0.75;
    Device.screenType = ScreenType.tablet;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await setUpRepositoryCubit();
    await getIt<PublicationCubit>().publicationTrouvee();
  });

  group('test de l\'affichage de la conversation "Hors Parcours"', () {
    testWidgets('Afficher la conversation', (final WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<ParcoursCubit>(
              create: (final _) {
                final ParcoursCubit cubit =
                    ParcoursCubit(parcoursRepository: ParcoursRepository())
                      ..emit(
                        ParcoursEnCoursState(
                          ParcoursBuilder().build(),
                          0,
                          const <Widget>[],
                          const <int, bool>{},
                        ),
                      );
                return cubit;
              },
              child: BlocBuilder<ParcoursCubit, ParcoursState>(
                builder:
                    (final BuildContext context, final ParcoursState state) {
                  if (state is! ParcoursEnCoursState) {
                    return const SizedBox();
                  }

                  return PageDetailOeuvre(
                    dansParcours: false,
                    oeuvre: state.parcours.oeuvres.first.oeuvre!,
                    dansGrilleOeuvres: false,
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(milliseconds: 1000));

      final Finder richTextFinder = find.byWidgetPredicate(
        (final Widget widget) =>
            widget is RichText &&
            (widget.text.toPlainText() ==
                "Cette œuvre n'est pas dans ton parcours, mais tu peux quand même voir ses infos si tu veux !"),
      );
      expect(richTextFinder, findsOneWidget);
    });
    testWidgets('Ne pas afficher la conversation',
        (final WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<ParcoursCubit>(
              create: (final _) {
                final ParcoursCubit cubit =
                    ParcoursCubit(parcoursRepository: ParcoursRepository())
                      ..emit(
                        ParcoursEnCoursState(
                          ParcoursBuilder().build(),
                          0,
                          const <Widget>[],
                          const <int, bool>{},
                        ),
                      );
                return cubit;
              },
              child: BlocBuilder<ParcoursCubit, ParcoursState>(
                builder:
                    (final BuildContext context, final ParcoursState state) =>
                        PageDetailOeuvre(
                  dansParcours: true,
                  oeuvre: state.parcours!.oeuvres.first.oeuvre!,
                  dansGrilleOeuvres: false,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(milliseconds: 1000));

      final Finder richTextFinder = find.byWidgetPredicate(
        (final Widget widget) =>
            widget is RichText &&
            (widget.text.toPlainText() ==
                "Cette œuvre n'est pas dans ton parcours, mais tu peux quand même voir ses infos si tu veux !"),
      );
      expect(richTextFinder, findsNothing);
    });

    testWidgets('Ne pas afficher la conversation quand on est hors parcours',
        (final WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<ParcoursCubit>(
              create: (final _) {
                final ParcoursCubit cubit =
                    ParcoursCubit(parcoursRepository: ParcoursRepository())
                      ..emit(
                        const ParcoursInitial(),
                      );
                return cubit;
              },
              child: BlocBuilder<ParcoursCubit, ParcoursState>(
                builder:
                    (final BuildContext context, final ParcoursState state) =>
                        PageDetailOeuvre(
                  dansParcours: false,
                  oeuvre: OeuvreBuilder().build(),
                  dansGrilleOeuvres: false,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(milliseconds: 1000));

      final Finder richTextFinder = find.byWidgetPredicate(
        (final Widget widget) =>
            widget is RichText &&
            (widget.text.toPlainText() ==
                "Cette œuvre n'est pas dans ton parcours, mais tu peux quand même voir ses infos si tu veux !"),
      );
      expect(richTextFinder, findsNothing);
    });

    testWidgets(
        'test de la page détail oeuvre quand on viens de la grille oeuvre (visite libre) avec anecdote hors parcours',
        (final WidgetTester tester) async {
      final Widget widget = MaterialApp(
        home: Scaffold(
          body: BlocProvider<ParcoursCubit>(
            create: (final _) {
              final ParcoursCubit cubit =
                  ParcoursCubit(parcoursRepository: ParcoursRepository())
                    ..emit(
                      const ParcoursInitial(),
                    );
              return cubit;
            },
            child: BlocBuilder<ParcoursCubit, ParcoursState>(
              builder:
                  (final BuildContext context, final ParcoursState state) =>
                      PageDetailOeuvre(
                dansParcours: false,
                oeuvre: OeuvreBuilder().build(
                    anecdotesHorsParcours: AnecdotesBuilder().buildMany(2)),
                dansGrilleOeuvres: true,
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.byType(PageDetailOeuvre), findsOneWidget);

      expect(find.text('Trouvons cette oeuvre !'), findsOneWidget);
      expect(find.text("Dis m'en plus !"), findsOneWidget);
    });

    testWidgets(
        'test de la page détail oeuvre quand on viens de la grille oeuvre (visite libre) sans anecdote hors parcours',
        (final WidgetTester tester) async {
      final Widget widget = MaterialApp(
        home: Scaffold(
          body: BlocProvider<ParcoursCubit>(
            create: (final _) {
              final ParcoursCubit cubit =
                  ParcoursCubit(parcoursRepository: ParcoursRepository())
                    ..emit(
                      const ParcoursInitial(),
                    );
              return cubit;
            },
            child: BlocBuilder<ParcoursCubit, ParcoursState>(
              builder:
                  (final BuildContext context, final ParcoursState state) =>
                      PageDetailOeuvre(
                dansParcours: false,
                oeuvre: OeuvreBuilder().build(),
                dansGrilleOeuvres: true,
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.byType(PageDetailOeuvre), findsOneWidget);

      expect(find.text("Trouve l'oeuvre dans le musée !"), findsOneWidget);
      expect(find.text("Dis m'en plus !"), findsNothing);
    });
  });
}
