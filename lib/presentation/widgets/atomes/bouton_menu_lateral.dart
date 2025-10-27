import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BoutonMenuLateral extends StatelessWidget {
  const BoutonMenuLateral({
    required this.texte,
    required this.iconPrimaire,
    required this.iconSecondaire,
    required this.chemin,
    this.iconSecondairePaddingbottom = 0,
    this.iconSecondairePaddingtop = 0,
    super.key,
  });

  final String iconPrimaire;

  final String chemin;

  final String iconSecondaire;

  final double iconSecondairePaddingbottom;

  final double iconSecondairePaddingtop;

  final String texte;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: () async {
      await Navigator.pushNamed(context, chemin);
    },
    child: Row(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(left : AppEspacements.normal),
              child: Image(
                image: AssetImage(iconPrimaire),
                color: AppCouleurs.principale,
                width: Device.screenType == ScreenType.tablet ? 20.sp : 22.sp,
              ),
            ),
            SizedBox(
              width: 2.w,
            ),
            Texte(contenu: texte, taille: AppPolices.titre1),
            Padding(
              padding: EdgeInsets.only(
                bottom: iconSecondairePaddingbottom,
                top: iconSecondairePaddingtop,
              ),
              child: Image(
                image: AssetImage(iconSecondaire),
                color: AppCouleurs.principale,
                width: Device.screenType == ScreenType.tablet ? 20.sp : 22.sp,
              ),
            ),
          ],
        ),
  );
}
