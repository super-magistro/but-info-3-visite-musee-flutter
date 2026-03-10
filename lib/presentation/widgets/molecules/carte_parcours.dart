import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/indicateur_nombre_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/organismes/info_parcours_scenarise.dart';

import '../../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';

class CarteParcours extends StatelessWidget {
  const CarteParcours({
    required this.infos,
    required this.callback,
    required this.nomParcours,
    required this.imageFond,
    required this.nbOeuvre,
    required this.isParcoursScenarise,
    this.temps,
    super.key,
  });

  final InfosCarteParcours infos;
  final VoidCallback callback;
  final String nomParcours;
  final String imageFond;
  final int nbOeuvre;
  final bool isParcoursScenarise;
  final int? temps;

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
                Colors.black.withValues(alpha: 0.6),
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
                    child: SizedBox(
                      // Remplacement de Container(width: 50.w)
                      width:
                          double.infinity, // Prend toute la largeur de la carte
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          if (isParcoursScenarise)
                            Expanded(
                              child: infoParcoursScenarise(
                                note: infos.note,
                                nbNotation: infos.nbNote,
                                temps: infos.temps,
                              ),
                            ),
                          SizedBox(width: AppEspacements.petit),
                          IndicateurNombreOeuvre(
                            nbOeuvre: nbOeuvre,
                            afficherTexteOeuvres: false,
                          ),
                        ],
                      ),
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
