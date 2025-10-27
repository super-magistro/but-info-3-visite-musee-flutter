import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BoutonSynchronisation extends StatelessWidget {
  const BoutonSynchronisation({
    required this.text,
    required this.onPressed,
    required this.couleur,
    super.key,
    this.alignement = Alignment.center,
    this.taille = 57,
    this.couleurTexte = AppCouleurs.blanc,
  });

  final String text;
  final Alignment alignement;
  final double taille;
  final Color couleur;
  final Color couleurTexte;
  final void Function() onPressed;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onPressed,
    child: SizedBox(
      width: taille.sp,
      height: 30.sp,
      child: Stack(
        alignment: alignement,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.file_download_outlined,
                        color: couleur,
                        size: 25.sp,
                  ),
                  Texte(
                    contenu: text,
                    taille: AppPolices.boutonTexte1.copyWith(color: couleurTexte),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
