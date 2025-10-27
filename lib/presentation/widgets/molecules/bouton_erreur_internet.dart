import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BoutonErreurInternet extends StatelessWidget {
  const BoutonErreurInternet({
    required this.text,
    required this.couleurMusee,
    super.key,
    this.alignement = Alignment.center,
    this.contenuTexte = 'Erreur internet ...',
    this.taille = 57,
    this.couleurTexte = AppCouleurs.blanc,
  });
  final String contenuTexte ;
  final String text;
  final Alignment alignement;
  final double taille;
  final Color couleurMusee;
  final Color couleurTexte;

  @override
  Widget build(final BuildContext context) => SizedBox(
    width: taille.sp,
    height: 30.sp,
    child: Stack(
      alignment: alignement,
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
            Icon(
                  Icons.wifi_off,
                  color: couleurMusee,
                  size: 25.sp,
                ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Texte(
                    contenu: text,
                    taille: AppPolices.boutonTexte1.copyWith(color: couleurTexte),
                  ),
                ),
              ),
            ],
          ),
    ),
    ],
    ),
        );
}
