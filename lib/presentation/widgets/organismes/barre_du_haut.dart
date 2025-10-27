import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';

class BarreDuHaut extends StatelessWidget {
  const BarreDuHaut({
    required this.titre,
    super.key,
  });

  final String titre;

  @override
  Widget build(final BuildContext context) => SizedBox(
        width: 100.w,
        height: Device.screenType == ScreenType.tablet ? 10.h : 15.h,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppCouleurs.menu,
            borderRadius: AppDecoration.basGrandRadius,
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppEspacements.moyenGrand,
              ),
              child: Row(
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(right: AppEspacements.petit),
                    child: BoutonRetour(
                      onTap: () async {
                        await Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/page_accueil',
                          (final Route<dynamic> route) => false,
                        );
                      },
                      alignement: Alignment.centerRight,
                    ),
                  ),
                  Text(
                    titre,
                    style:
                        AppPolices.titre3.copyWith(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
