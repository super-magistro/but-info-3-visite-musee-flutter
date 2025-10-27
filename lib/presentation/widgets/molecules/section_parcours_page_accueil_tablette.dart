import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/carte_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/carte_parcours_detaillee.dart';
import 'package:visite_musee/routes/app_router.dart';

class SectionParcoursPageAccueilTablette extends StatelessWidget {
  const SectionParcoursPageAccueilTablette({
    required this.parcoursMoment,
    required this.parcours,
    required this.musee,
    super.key,
  });

  final Parcours parcoursMoment;
  final List<Parcours> parcours;
  final Musee musee;

  @override
  Widget build(final BuildContext context) {
    final List<Parcours> parcoursLaterauxTablette = <Parcours>[];
    final List<Parcours> parcoursGrilleTablette = <Parcours>[];

    for (final Parcours unParcours in parcours) {
      if (unParcours.id != parcoursMoment.id) {
        if (parcoursLaterauxTablette.length < 2) {
          parcoursLaterauxTablette.add(unParcours);
        } else {
          parcoursGrilleTablette.add(unParcours);
        }
      }
    }

    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            SizedBox(
              width: AppEspacements.tailleParcoursMoment,
              height: AppEspacements.tailleParcoursMoment,
              child: CarteParcoursDetaillee(
                onClick: () {
                  BlocProvider.of<ParcoursCubit>(context)
                      .lancerParcours(parcoursMoment.id, musee);

                  unawaited(
                    Navigator.of(context).pushNamed(
                      '/page_details_parcours',
                      arguments:
                          PageDetailParcoursArguments(parcoursMoment, true),
                    ),
                  );
                },
                couleurMusee: AppCouleurs.principale,
                parcours: parcoursMoment,
              ),
            ),
            SizedBox(
              height: AppEspacements.tailleParcoursMoment,
              width: AppEspacements.tailleCaseParcours,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  for (final Parcours parcours in parcoursLaterauxTablette)
                    SizedBox(
                      height: AppEspacements.tailleCaseParcours,
                      width: AppEspacements.tailleCaseParcours,
                      child: CarteParcours(
                        callback: () {
                          BlocProvider.of<ParcoursCubit>(context)
                              .lancerParcours(parcours.id, musee);
                          unawaited(
                            Navigator.of(context).pushNamed(
                              '/page_details_parcours',
                              arguments:
                                  PageDetailParcoursArguments(parcours, false),
                            ),
                          );
                        },
                        imageFond: parcours.image,
                        nomParcours: parcours.titre,
                        nbOeuvre: parcours.oeuvres.length,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (parcoursGrilleTablette.isNotEmpty)
          Column(
            children: <Widget>[
              SizedBox(height: AppEspacements.espacementGrille),
              GridView.builder(
                itemCount: parcoursGrilleTablette.length,
                shrinkWrap: true,
                // Permet de fixer la grille dans la page
                physics: const ClampingScrollPhysics(),
                // Permet de fixer la grille dans la page
                itemBuilder: (final BuildContext context, final int index) =>
                    parcoursLaterauxTablette
                            .contains(parcoursGrilleTablette[index])
                        ? Container()
                        : CarteParcours(
                            callback: () {
                              BlocProvider.of<ParcoursCubit>(context)
                                  .lancerParcours(
                                parcoursGrilleTablette[index].id,
                                musee,
                              );
                              unawaited(
                                Navigator.of(context).pushNamed(
                                  '/page_details_parcours',
                                  arguments: PageDetailParcoursArguments(
                                    parcoursGrilleTablette[index],
                                    false,
                                  ),
                                ),
                              );
                            },
                            imageFond: parcoursGrilleTablette[index].image,
                            nomParcours: parcoursGrilleTablette[index].titre,
                            nbOeuvre:
                                parcoursGrilleTablette[index].oeuvres.length,
                          ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: AppEspacements.espacementGrille,
                  mainAxisSpacing: AppEspacements.espacementGrille,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
