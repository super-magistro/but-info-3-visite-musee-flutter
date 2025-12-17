import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_quitter_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/logo_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_parcours.dart';

class BarreDuHautParcours extends StatelessWidget {
  final GlobalKey exitKey;
  const BarreDuHautParcours({
    required this.exitKey,
    super.key,
  });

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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const LogoParcours(),
                  const TitreParcours(),
                  const Spacer(),
                  BoutonQuitterParcours(keyTuto: exitKey),
                ],
              ),
            ),
          ),
        ),
      );
}
