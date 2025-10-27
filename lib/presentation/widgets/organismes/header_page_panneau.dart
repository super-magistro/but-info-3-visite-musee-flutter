import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/image_musee.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/degrade_noir.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/atomes/titre.dart';

class HeaderPagePanneau extends StatelessWidget {
  const HeaderPagePanneau({
    required this.nomOeuvre,
    required this.image,
    this.dateOeuvre,
    this.auteurOeuvre,
    super.key,
  });

  final String nomOeuvre;
  final String? dateOeuvre;
  final String? auteurOeuvre;
  final ImageMusee image;

  @override
  Widget build(final BuildContext context) {
    final double hauteur = 31.h;
    final bool hasAuteur = auteurOeuvre != '' && auteurOeuvre != null;
    final bool hasDate = dateOeuvre != '' && dateOeuvre != null;
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: hauteur,
        width: double.infinity,
        child: Stack(
          children: <Widget>[
            Container(
              width: double.infinity,
              height: hauteur,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: ImageStockage(image.nom),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),
            const DegradeNoir(),
            Padding(
              padding: EdgeInsets.only(
                left: AppEspacements.normal,
                bottom: AppEspacements.grand,
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Titre(
                      contenu: nomOeuvre,
                      couleur: AppCouleurs.blanc,
                    ),
                    if (hasAuteur)
                      Texte(
                        overflow: TextOverflow.ellipsis,
                        contenu: auteurOeuvre!,
                        taille: AppPolices.normalTexte,
                      ),
                    if (!hasDate && hasAuteur) SizedBox(height: 2.h),
                    if (hasDate)
                      Texte(
                        overflow: TextOverflow.ellipsis,
                        contenu: dateOeuvre!,
                        taille: AppPolices.normalTexte,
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
}
