import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class SpinnerSynchro extends StatelessWidget {
  const SpinnerSynchro({
    required this.couleurMusee,
    super.key,
    this.contenuTexte = 'Chargement...',
    this.taille = 57,
    this.couleurTexte = AppCouleurs.blanc,
    this.alignement = Alignment.center,}
      );
  final String contenuTexte ;
  final Alignment alignement;
  final double taille;
  final Color couleurMusee;
  final Color couleurTexte;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: EdgeInsets.all(AppEspacements.tresPetit)
        .copyWith(top: AppEspacements.petit),
    child: SizedBox(
      width: taille.sp,
      height: 30.sp,
      child: Stack(
        alignment: alignement,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: CircularProgressIndicator(
              color: AppCouleurs.principale,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              children: <Widget>[
                SizedBox(
                  width: 17.sp,
                ),
                Texte(
                    contenu: contenuTexte,
                    taille: AppPolices.boutonTexte1.copyWith(color: couleurTexte),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
