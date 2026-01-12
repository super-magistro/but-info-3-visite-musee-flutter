import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BienvenueGalerie extends StatelessWidget {
  const BienvenueGalerie({
    super.key,
  });

  @override
  Widget build(final BuildContext context) => Container(
        padding: EdgeInsets.only(
          top: Device.screenType == ScreenType.tablet ? 2.h : 0.h,
        ),
        child: Row(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(top: 1.2.h, right: 2.5.w),
              child: Image(
                image: const AssetImage('assets/icons/icon_gallery.png'),
                color: AppCouleurs.principale,
                width: 14.w,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 1.2.h, top: 3.1.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Texte(
                    contenu: 'Bienvenue dans votre ',
                    taille: AppPolices.titre3.copyWith(fontSize: 18.sp),
                  ),
                  Texte(
                    contenu: 'galerie',
                    taille: AppPolices.grandTitre.copyWith(fontSize: 18.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
