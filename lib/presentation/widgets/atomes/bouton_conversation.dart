import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class BoutonPourConversation {
  BoutonPourConversation(
    String this.texte,
    VoidCallback this.callback,
    Color this.couleur,
  );

  final String texte;
  VoidCallback callback;
  final Color couleur;
}

class BoutonsConversation extends StatelessWidget {
  final List<BoutonPourConversation> boutons;

  const BoutonsConversation({
    required this.boutons,
    super.key,
  });

  @override
  Widget build(final BuildContext context) => Wrap(
        alignment: WrapAlignment.end,
        runSpacing: 16, // space between the lines
        children: boutons
            .map(
              (final BoutonPourConversation bouton) => Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.sp),
                child: ElevatedButton(
                  onPressed: bouton.callback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bouton.couleur,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDecoration.boutonRadius,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 10.sp,
                      horizontal:
                          Device.screenType == ScreenType.tablet ? 10.sp : 3.sp,
                    ),
                    child: Text(
                      bouton.texte,
                      style: AppPolices.paragrapheTexte1,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      );
}
