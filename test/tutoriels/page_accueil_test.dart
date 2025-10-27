import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/widgets/molecules/tutoriel_visite_libre.dart';


void main() {
  setUpAll(() async {
    dotenv.testLoad(fileInput: File('./.env').readAsStringSync());
    TestWidgetsFlutterBinding.ensureInitialized();
    Device.width = 500;
    Device.height = 500;
    Device.orientation = Orientation.portrait;
    Device.pixelRatio = 2.0;
    Device.aspectRatio = 0.75;
    Device.screenType = ScreenType.tablet;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await setUpRepositoryCubit();
    await getIt<PublicationCubit>().publicationTrouvee();
  });

  testWidgets('Le TutorielVisiteLibre afficher les bons dialogues',
      (final WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TutorielVisiteLibre(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 10));

    final String text1 =
        'Salut ! Je suis ${getIt<PublicationCubit>().musee?.nomAvatar ?? ''}, ton guide pour la visite libre du musée !';
    const String text2 =
        "Quand tu verras un QR code lors de ta visite dans le musée, scanne-le en cliquant sur le bouton ￼ que tu retrouveras en bas à droite de l'écran. Et je t'en dirai plus sur l'œuvre !";

    const String text3 = "Merci pour l'info !";
    int index = 0;
    for (final Widget widget in tester.allWidgets) {
      if (widget is RichText) {
        switch (index) {
          case 0:
            expect(widget.text.toPlainText(), text1);
          case 1:
            expect(widget.text.toPlainText(), text2);
          case 2:
            expect(widget.text.toPlainText(), text3);
        }

        index++;
      }
    }
  });
}
