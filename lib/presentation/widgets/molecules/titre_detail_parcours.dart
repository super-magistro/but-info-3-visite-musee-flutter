import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/molecules/indicateur_nombre_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/molecules/tag.dart';

class TitreDetailParcours extends StatelessWidget {
  const TitreDetailParcours({
    required this.titre,
    required this.nbOeuvre,
    this.estParcoursDuMoment = false,
    super.key,
  });

  final bool estParcoursDuMoment;
  final String titre;
  final int nbOeuvre;

  @override
  Widget build(final BuildContext context) => SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: EdgeInsets.only(
            left: AppEspacements.normal,
            right: AppEspacements.normal,
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: AppEspacements.normal),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (estParcoursDuMoment)
                      Padding(
                        padding: EdgeInsets.only(bottom: AppEspacements.petit),
                        child: const Tag(
                          nom: 'Parcours du moment',
                        ),
                      ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.7,
                      child: Text(
                        titre,
                        style: AppPolices.titre4enGras,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                IndicateurNombreOeuvre(
                  nbOeuvre: nbOeuvre,
                  grandAffichage: true,
                ),
              ],
            ),
          ),
        ),
      );
}
