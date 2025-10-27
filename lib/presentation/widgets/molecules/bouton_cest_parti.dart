import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/rond.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BoutonCestParti extends StatelessWidget {

  const BoutonCestParti({
    required this.onTap,

    required this.couleurMusee,
    Key? key,
    this.contenuTexte = "C'EST PARTI",
    this.alignement = Alignment.center,
    this.taille = 57,
    this.couleurTexte = AppCouleurs.blanc,

  }) : super(key: key);
  final String contenuTexte;
  final Alignment alignement;
  final double taille; // adapt the size for a long text
  final Color couleurMusee;
  final Color couleurTexte;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(AppEspacements.tresPetit)
            .copyWith(top: AppEspacements.petit),
        child: SizedBox(
          width: taille.sp,
          height: 30.sp,
          child: Stack(
            alignment: alignement,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Rond(
                  taille: 30.sp,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  children: [
                    SizedBox(
                      width: 17.sp,
                    ),
                    Texte( contenu:
                      contenuTexte,
                      taille:
                          AppPolices.boutonTexte1.copyWith(color: couleurTexte),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: AppEspacements.tresPetit),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: couleurTexte,
                        size: 21.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
