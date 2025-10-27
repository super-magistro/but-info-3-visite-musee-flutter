import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/indicateur_nombre_oeuvre.dart';

class CarteParcours extends StatelessWidget {
  const CarteParcours({
    required this.callback,
    required this.nomParcours,
    required this.imageFond,
    required this.nbOeuvre,
    super.key,
  });

  final VoidCallback callback;
  final String nomParcours;
  final String imageFond;
  final int nbOeuvre;

  @override
  Widget build(final BuildContext context) => GestureDetector(
        onTap: callback,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppDecoration.normalRadius,
            image: DecorationImage(
              image: ImageStockage(imageFond),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.6),
                BlendMode.darken,
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(
              Device.screenType == ScreenType.tablet
                  ? AppEspacements.petit
                  : AppEspacements.normal,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Flexible(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        IndicateurNombreOeuvre(
                          nbOeuvre: nbOeuvre,
                          afficherTexteOeuvres: false,
                        ),
                      ],
                    ),
                  ),
                  Texte(
                    contenu: nomParcours,
                    taille: AppPolices.titre2.copyWith(
                      fontSize:
                          Device.screenType == ScreenType.tablet ? 16.sp : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
