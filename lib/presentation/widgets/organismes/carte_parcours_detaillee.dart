import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/molecules/details_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/indicateur_nombre_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/molecules/tag.dart';

class CarteParcoursDetaillee extends StatelessWidget {
  const CarteParcoursDetaillee({
    required this.parcours,
    required this.couleurMusee,
    required this.onClick,
    super.key,
    this.nomTag = 'Parcours du moment',
  });

  final Parcours parcours;
  final String nomTag;
  final Color couleurMusee;
  final VoidCallback onClick;

  @override
  Widget build(final BuildContext context) => SizedBox(
        child: GestureDetector(
          onTap: onClick,
          child: Container(
            key: const Key(
              'carte-parcours-moment',
            ),
            width: 95.w,
            height: 95.w,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: ImageStockage(parcours.image),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.6),
                  BlendMode.darken,
                ),
              ),
              borderRadius: AppDecoration.normalRadius,
            ),
            child: Padding(
              padding: EdgeInsets.only(
                top: Device.screenType == ScreenType.tablet
                    ? AppEspacements.petit
                    : AppEspacements.normal,
                left: AppEspacements.normal,
                right: AppEspacements.normal,
                bottom: AppEspacements.normal,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Flexible(
                          flex: 2,
                          child: Tag(
                            nom: nomTag,
                          ),
                        ),
                        Flexible(
                          child: IndicateurNombreOeuvre(
                            nbOeuvre: parcours.oeuvres.length,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DetailsParcours(
                    description: parcours.descriptionCourte,
                    nbMaxLigne: 3,
                    duree: parcours.duree.length,
                    nbOeuvres: parcours.oeuvres.length,
                    nomParcours: parcours.titre,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
