import 'package:flutter/cupertino.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BoutonActionConversation extends StatelessWidget {
  const BoutonActionConversation(
      {required this.texte,
        required this.onTap,
        required this.messageFontSize,
        Key? key,
        this.icon,})
      : super(key: key);
  final String texte;
  final VoidCallback onTap;
  final Image? icon;
  final double messageFontSize;

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding = Device.screenType == ScreenType.tablet ? 3.w : 5.w;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 5.h,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        decoration: BoxDecoration(
          color: AppCouleurs.principale,
          borderRadius: AppDecoration.normalRadius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Texte(
              contenu: texte,
              taille: AppPolices.petitTexte.copyWith(fontSize: messageFontSize),
            ),
          ],
        ),
      ),
    );
  }
}