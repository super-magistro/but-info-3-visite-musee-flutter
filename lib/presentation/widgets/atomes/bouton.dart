import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class Bouton extends StatelessWidget {
  const Bouton({
    required this.onPressed,
    this.texte = '',
    this.largeur,
    this.icone,
    super.key,
  });

  final double? largeur;
  final String texte;
  final String? icone;
  final VoidCallback onPressed;

  @override
  Widget build(final BuildContext context) => ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          surfaceTintColor: AppCouleurs.principale,
          backgroundColor: AppCouleurs.principale,
          foregroundColor: AppCouleurs.blanc,
        ),
        child: Container(
          padding: EdgeInsets.all(10.sp),
          width: largeur,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              Text(
                texte,
                style: AppPolices.paragrapheTexte1,
              ),
              if (icone != null)
                Image.asset(
                  icone!,
                  width: 20.sp,
                  color: AppCouleurs.blanc,
                ),
            ],
          ),
        ),
      );
}
