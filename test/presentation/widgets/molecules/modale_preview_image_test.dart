import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/presentation/widgets/molecules/modale_preview_image.dart';

class MockNavigatorObserver extends NavigatorObserver {
  int popCount = 0;

  @override
  void didPop(Route route, Route? previousRoute) {
    popCount++;
    super.didPop(route, previousRoute);
  }
}

void main() {
  group('ModalePreviewImage Tests', () {
    late MockNavigatorObserver mockObserver;

    setUp(() {
      mockObserver = MockNavigatorObserver();
    });

    Future<void> _pumpModale(WidgetTester tester, String path) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [mockObserver],
          home: ModalePreviewImage(cheminImage: path),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Doit afficher une Image.asset si le chemin commence par "assets/"', (tester) async {
      await _pumpModale(tester, 'assets/images/test.png');

      expect(find.byType(Image), findsOneWidget);

      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('Le clic sur la croix doit fermer (pop) la modale', (tester) async {
      await _pumpModale(tester, 'assets/images/test.png');

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(mockObserver.popCount, 1);
    });

    testWidgets('Le clic sur le fond transparent doit fermer la modale', (tester) async {
      await _pumpModale(tester, 'assets/images/test.png');

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(mockObserver.popCount, 1);
    });

    testWidgets('Le clic sur l\'image NE DOIT PAS fermer la modale (pour le zoom)', (tester) async {
      await _pumpModale(tester, 'assets/images/test.png');

      final imageContentFinder = find.byIcon(Icons.broken_image);

      expect(imageContentFinder, findsOneWidget);

      await tester.tap(imageContentFinder);
      await tester.pumpAndSettle();

      expect(mockObserver.popCount, 0);
    });
  });
}
