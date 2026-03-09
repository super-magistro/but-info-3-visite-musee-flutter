import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    dotenv.testLoad(fileInput: 'COULEUR_MUSEE="#D86018"');
  });

  Widget construireWidgetTestable({required Widget child}) {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          home: Scaffold(
            body: child,
          ),
        );
      },
    );
  }

  group('Calque Widget Tests', () {
    testWidgets('Calque inactif : le corps est visible sans flou et ignorePointer est false', (WidgetTester tester) async {
      await tester.pumpWidget(construireWidgetTestable(
        child: Calque(
          alerteActive: false,
          nomImage: 'zarafa_introduction_enquête.png',
          texteAlerte: 'Test Titre',
          onTap: () {},
          body: const Text('Contenu du corps'),
        ),
      ));

      expect(find.text('Contenu du corps'), findsOneWidget);

      final ignorePointerFinder = find.byType(IgnorePointer);
      final IgnorePointer ignorePointer = tester.widget(ignorePointerFinder.first);
      expect(ignorePointer.ignoring, isFalse);

      expect(find.byType(Image), findsNothing);
    });

    testWidgets('Calque actif : le corps est flouté et ignorePointer est true', (WidgetTester tester) async {

      await tester.pumpWidget(
        construireWidgetTestable(
          child: Calque(
            alerteActive: true,
            nomImage: 'zarafa_introduction_enquête.png',
            texteAlerte: 'Test Titre',
            onTap: () {},
            body: const Text('Contenu du corps'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final ignorePointerFinder = find.descendant(
          of: find.byType(Calque),
          matching: find.byType(IgnorePointer)
      ).first;

      final IgnorePointer ignorePointer = tester.widget(ignorePointerFinder);
      expect(ignorePointer.ignoring, isTrue);

      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('Mode classique (!estCalqueIntroduction) : affiche le titre en bas', (WidgetTester tester) async {
      await tester.pumpWidget(construireWidgetTestable(
        child: Calque(
          alerteActive: true,
          estCalqueIntroduction: false,
          nomImage: 'zarafa_introduction_enquête.png',
          texteAlerte: 'Attention événement',
          onTap: () {},
          body: const SizedBox(),
        ),
      ));

      await tester.pumpAndSettle();

      expect(find.text('Attention événement'), findsWidgets);
      expect(find.byType(SvgPicture), findsNothing);
    });

    testWidgets('Mode introduction (estCalqueIntroduction) : affiche la bulle et la mission', (WidgetTester tester) async {
      Device.screenType = ScreenType.mobile;

      await tester.pumpWidget(construireWidgetTestable(
        child: Calque(
          alerteActive: true,
          estCalqueIntroduction: true,
          nomImage: 'zarafa_introduction_enigme.png',
          texteAlerte: 'Nouvelle énigme',
          texteMission: 'Ma mission secrète',
          onTap: () {},
          body: const SizedBox(),
        ),
      ));

      await tester.pumpAndSettle();

      expect(find.text('Nouvelle énigme'), findsWidgets);
      expect(find.textContaining('Ma mission secrète', findRichText: true), findsOneWidget);
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('Le tap sur le calque appelle la fonction onTap', (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(construireWidgetTestable(
        child: Calque(
          alerteActive: true,
          nomImage: 'zarafa_introduction_enquête.png',
          texteAlerte: 'Titre',
          onTap: () => tapped = true,
          body: const SizedBox.expand(),
        ),
      ));

      await tester.pumpAndSettle();

      await tester.tap(find.byType(Calque));
      expect(tapped, isTrue);
    });
  });
}
