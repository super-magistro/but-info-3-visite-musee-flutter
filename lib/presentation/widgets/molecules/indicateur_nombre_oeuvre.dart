import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class IndicateurNombreOeuvre extends StatelessWidget {
  const IndicateurNombreOeuvre({
    required this.nbOeuvre,
    this.afficherTexteOeuvres = true,
    this.grandAffichage = false,
    super.key,
  });

  final int nbOeuvre;

  final bool grandAffichage;

  final bool afficherTexteOeuvres;

  @override
  Widget build(final BuildContext context) {
    final double taille = 25.sp;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: Container(
            width: taille,
            height: taille,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/icons/icon_star.png'),
                colorFilter:
                    ColorFilter.mode(AppCouleurs.blanc, BlendMode.srcIn),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(AppEspacements.petit),
              child: FittedBox(
                child: Center(
                  child: Text(
                    '$nbOeuvre',
                    style: AppPolices.creditTexte,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (afficherTexteOeuvres)
          Texte(contenu: 'œuvres', taille: AppPolices.creditTexte),
      ],
    );
  }
}
