import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    try {
      dotenv.testLoad(fileInput: File('./.env').readAsStringSync());
    } catch (_) {
      dotenv.testLoad(fileInput: 'COULEUR_MUSEE="#D86018"');
    }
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
      
      // On vérifie qu'IgnorePointer n'ignore pas les interactions
      final ignorePointerFinder = find.byType(IgnorePointer);
      final IgnorePointer ignorePointer = tester.widget(ignorePointerFinder.first);
      expect(ignorePointer.ignoring, isFalse);

      // L'image ne devrait pas être affichée (currentAnimationValue == 0)
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('Calque actif : le corps est flouté et ignorePointer est true', (WidgetTester tester) async {

      // Plus besoin de rajouter ResponsiveSizer ici, construireWidgetTestable le fait !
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

      // On attend la fin de l'animation d'ouverture
      await tester.pumpAndSettle();

      // On cherche l'IgnorePointer spécifiquement dans le Calque
      final ignorePointerFinder = find.descendant(
          of: find.byType(Calque),
          matching: find.byType(IgnorePointer)
      ).first;

      final IgnorePointer ignorePointer = tester.widget(ignorePointerFinder);
      expect(ignorePointer.ignoring, isTrue);

      // L'image de la girafe doit être présente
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

      // Devrait trouver le texte de l'alerte (il y en a 2 pour l'effet de stroke)
      expect(find.text('Attention événement'), findsWidgets);
      // Pas de bulle SVG en mode classique
      expect(find.byType(SvgPicture), findsNothing);
    });

    testWidgets('Mode introduction (estCalqueIntroduction) : affiche la bulle et la mission', (WidgetTester tester) async {
      // On force un type d'écran téléphone pour le test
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

      // On tape sur le calque (le GestureDetector est à la racine de Calque)
      await tester.tap(find.byType(Calque));
      expect(tapped, isTrue);
    });
  });
}
