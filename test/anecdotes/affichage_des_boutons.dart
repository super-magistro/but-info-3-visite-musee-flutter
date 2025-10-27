import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/repository/parcours_repository.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/pages/pages_info_oeuvre/page_detail_oeuvre.dart';

import '../builders/parcours_builder.dart';

void main() {
  final TestWidgetsFlutterBinding binding =
      TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    dotenv.testLoad(fileInput: File('./.env').readAsStringSync());
    TestWidgetsFlutterBinding.ensureInitialized();
    Device.width = 600;
    Device.height = 1112;
    Device.orientation = Orientation.portrait;
    Device.pixelRatio = 2.0;
    Device.aspectRatio = 0.75;
    Device.screenType = ScreenType.tablet;
  });

  testWidgets('On enleve les boutons des anecdotes quand on clique dessus',
      (final WidgetTester tester) async {
    final Parcours parcours = ParcoursBuilder().build();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ParcoursCubit>(
          create: (_) {
            final ParcoursCubit cubit =
                ParcoursCubit(parcoursRepository: ParcoursRepository())
                  ..emit(
                    ParcoursEnCoursState(
                      parcours,
                      0,
                      const <Widget>[],
                      const <int, bool>{},
                    ),
                  );

            return cubit;
          },
          child: PageDetailOeuvre(
            dansParcours: true,
            oeuvre: parcours.oeuvres.first.oeuvre!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // trouver le bouton pour afficher les anecdotes et cliquer dessus
    final Finder boutonAnecdote = find.byType(ElevatedButton).at(1);
    // tester que le bouton est présent
    expect(boutonAnecdote, findsOneWidget);

    await tester.tap(boutonAnecdote);

    await tester.pumpAndSettle(const Duration(seconds: 1));

    // verifier qu'il n'ya plus de ElevatedButton
    expect(find.byType(ElevatedButton).allCandidates.length, isNot(equals(2)));

    await tester.pumpAndSettle();
  });
}
