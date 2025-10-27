import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class Tag extends StatelessWidget {
  const Tag({
    required this.nom,
    final Key? key,
  }) : super(key: key);
  final String nom;

  @override
  Widget build(final BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppCouleurs.principale,
          borderRadius: AppDecoration.normalRadius,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppEspacements.petit,
            vertical: AppEspacements.tresPetit,
          ),
          child: Texte(
            contenu: nom,
            taille: Device.screenType == ScreenType.tablet
                ? AppPolices.petitTexte
                : AppPolices.petitTexte.copyWith(fontSize: 3.5.w),
          ),
        ),
      );
}
