import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BoutonMenu extends StatelessWidget {
  const BoutonMenu({
    required this.chemin,
    required this.image,
    required this.taille,
    required this.texte,
    required this.indexActif,
    required this.indexOngletActif,
    required this.fonctionnel,
    super.key,
  });

  final String chemin;
  final String image;
  final double taille;
  final String texte;
  final int indexActif;
  final int indexOngletActif;
  final bool fonctionnel;

  @override
  Widget build(final BuildContext context) => GestureDetector(
      onTap: fonctionnel?() async {
        await Navigator.pushNamedAndRemoveUntil(
          context,
          chemin,
              (final Route<dynamic> route) => false,
        );
      }:null,
      child: Column(
        children: <Widget>[
          Image(
            image: AssetImage(image),
            color: indexOngletActif == indexActif
                ? AppCouleurs.principale
                : AppCouleurs.blanc,
            width: taille.sp,
          ),
          Texte(
            contenu: texte.toUpperCase(),
            taille: TextStyle(
              color: indexOngletActif == indexActif
                  ? AppCouleurs.principale
                  : AppCouleurs.blanc,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
}
