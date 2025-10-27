import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class SectionPageAccueil extends StatelessWidget {
  const SectionPageAccueil({
    required this.texte,
    required this.iconPrimaire,
    required this.iconSecondaire,
    this.iconSecondairePaddingbottom = 0,
    this.iconSecondairePaddingtop = 0,
    super.key,
  });

  final String iconPrimaire;

  final String iconSecondaire;

  final double iconSecondairePaddingbottom;

  final double iconSecondairePaddingtop;

  final String texte;

  @override
  Widget build(final BuildContext context) => Row(
        children: <Widget>[
          Image(
            image: AssetImage(iconPrimaire),
            color: AppCouleurs.principale,
            width: Device.screenType == ScreenType.tablet ? 20.sp : 22.sp,
          ),
          SizedBox(
            width: AppEspacements.espacementIconeTitre,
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
      );
}
