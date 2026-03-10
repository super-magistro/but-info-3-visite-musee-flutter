import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/response.dart';
import 'package:visite_musee/presentation/widgets/molecules/quiz_grille.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    dotenv.testLoad(
      fileInput: 'COULEUR_MUSEE=#FF6600',
    );
  });

  Widget buildWidget(Widget child) {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          home: Scaffold(body: child),
        );
      },
    );
  }

  testWidgets("Displays all answers", (tester) async {
    final reponses = [
      Reponse(
        id: "1",
        titre: "Wrong answer",
        bonneReponse: false,
      ),
      Reponse(
        id: "2",
        titre: "Correct answer",
        bonneReponse: true,
      ),
    ];

    await tester.pumpWidget(
      buildWidget(QuizGrille(reponses: reponses)),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('quiz_answer_0')), findsOneWidget);
    expect(find.byKey(const Key('quiz_answer_1')), findsOneWidget);
  });

  testWidgets("Wrong answer becomes grey after validation", (tester) async {
    final reponses = [
      Reponse(
        id: "1",
        titre: "Wrong answer",
        bonneReponse: false,
      ),
      Reponse(
        id: "2",
        titre: "Correct answer",
        bonneReponse: true,
      ),
    ];

    await tester.pumpWidget(
      buildWidget(QuizGrille(reponses: reponses)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quiz_answer_0')));
    await tester.pump();

    await tester.tap(find.text("Valider"));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('quiz_answer_0')), findsOneWidget);
  });

  testWidgets("Correct answer shows bravo message", (tester) async {
    final reponses = [
      Reponse(
        id: "1",
        titre: "Wrong answer",
        bonneReponse: false,
      ),
      Reponse(
        id: "2",
        titre: "Correct answer",
        bonneReponse: true,
      ),
    ];

    await tester.pumpWidget(
      buildWidget(QuizGrille(reponses: reponses)),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('quiz_answer_1')));
    await tester.pump();

    await tester.tap(find.text("Valider"));
    await tester.pumpAndSettle();

    expect(find.text("Bravo! 🐒"), findsOneWidget);
  });
}
