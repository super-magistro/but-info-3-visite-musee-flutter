import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/presentation/widgets/molecules/selecteur_cadres_vertical.dart';

void main() {
  group('SelecteurCadresVertical Tests', () {

    testWidgets('Doit afficher les flèches et le bouton "sans cadre"', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SelecteurCadresVertical(
              frames: const [null, 'assets/cadres/zarafa.png'],
              initialFrame: null,
              onFrameSelected: (frame) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
      expect(find.byIcon(Icons.block), findsOneWidget);
    });

    // LE NOUVEAU TEST AVEC LE BON TITRE
    testWidgets('Doit passer a limage suivante en cliquant sur la fleche du BAS', (WidgetTester tester) async {
      String? cadreSelectionne = 'rien';

      final listeCadres = [null, 'assets/cadres/zarafa.png', 'assets/cadres/dino.png'];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SelecteurCadresVertical(
              frames: listeCadres,
              initialFrame: null, // Index 0
              onFrameSelected: (nouveauCadre) {
                cadreSelectionne = nouveauCadre;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // On clique précisément sur la flèche du bas
      await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
      await tester.pumpAndSettle();

      // Vérification : On doit être sur le cadre index 1
      expect(cadreSelectionne, 'assets/cadres/zarafa.png');
    });
  });
}