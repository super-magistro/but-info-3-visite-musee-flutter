import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/styles/variables.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BandeauPageAccueil extends StatelessWidget {
  const BandeauPageAccueil({
    required this.couleur,
    Key? key,
  }) : super(key: key);
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Device.width < petitEcran
          ? 17.h
          : 15.h,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const AssetImage(
            'assets/images_temporaires/img_scan.jpg',
          ),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.grey[500]!,
            BlendMode.modulate,
          ),
        ),
        color: Colors.grey,
        borderRadius: AppDecoration.normalRadius,
      ),
      child: Padding(
        padding: EdgeInsets.all(2.3.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 61.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Texte(
                    contenu: 'Tu aimes une œuvre ?',
                    taille: AppPolices.normalTexte,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Texte(
                    contenu:
                        "Si tu trouves une œuvre avec ce symbole, scanne-la pour obtenir plus d'informations sur l'œuvre.",
                    taille: AppPolices.petitTexte,
                  ),
                ],
              ),
            ),
            Container(
              width: 17.w,
              height: 17.w,
              decoration: BoxDecoration(
                color: AppCouleurs.principale,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: EdgeInsets.all(2.5.w),
                child: Image(
                  image: const AssetImage('assets/icons/icon_scan.png'),
                  color: AppCouleurs.blanc,
                  width: 20.w,
                  fit: BoxFit.fitHeight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
