import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcoursScenarise/parcoursScenarise_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcoursScenarise/parcoursScenarise_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/carte_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/carte_parcours_detaillee.dart';
import 'package:visite_musee/routes/app_router.dart';

import '../../../domain/models/parcours_scenarise.dart';
import '../../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../organismes/toggle_types_parcours.dart';

class SectionParcoursPageAccueilTablette extends StatelessWidget {
  const SectionParcoursPageAccueilTablette({
    required this.parcoursMoment,
    required this.parcours,
    required this.musee,
    this.parcoursScenarises,
    super.key,
  });

  final Parcours parcoursMoment;
  final List<Parcours> parcours;
  final Musee musee;
  final List<ParcoursScenarise>? parcoursScenarises;

  @override
  Widget build(final BuildContext context) {
    final List<Parcours> parcoursLaterauxTabletteClassiques = <Parcours>[];
    final List<Parcours> parcoursGrilleTabletteClassiques = <Parcours>[];
    final List<ParcoursScenarise> parcoursLaterauxTabletteScenarises =
        <ParcoursScenarise>[];
    final List<ParcoursScenarise> parcoursGrilleTabletteScenarises =
        <ParcoursScenarise>[];

    for (final Parcours unParcours in parcours) {
      if (unParcours.id != parcoursMoment.id) {
        if (parcoursLaterauxTabletteClassiques.length < 2) {
          parcoursLaterauxTabletteClassiques.add(unParcours);
        } else {
          parcoursGrilleTabletteClassiques.add(unParcours);
        }
      }
    }

    for (final ParcoursScenarise unParcoursScenarise in parcoursScenarises!) {
      if (parcoursLaterauxTabletteScenarises.length < 2) {
        parcoursLaterauxTabletteScenarises.add(unParcoursScenarise);
      } else {
        parcoursGrilleTabletteScenarises.add(unParcoursScenarise);
      }
    }

    return BlocBuilder<ParcoursScenariseCubit, ParcoursScenariseState>(
        builder: (context, state) {
      return Column(
        children: <Widget>[
          if (parcoursScenarises!.isNotEmpty)
            ToggleTypesParcours(
              isParcoursScenarisesSelected: state.isParcoursScenariseSelected,
              isDeviceTablet: true,
            ),
          SizedBox(
            height: AppEspacements.espacementGrille,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              SizedBox(
                width: AppEspacements.tailleParcoursMoment,
                height: AppEspacements.tailleParcoursMoment,
                child: CarteParcoursDetaillee(
                  onClick: () {
                    BlocProvider.of<ParcoursCubit>(context).lancerParcours(
                        parcoursMoment.id,
                        musee,
                        state.isParcoursScenariseSelected);

                    unawaited(
                      Navigator.of(context).pushNamed('/page_details_parcours',
                          arguments: !state.isParcoursScenariseSelected
                              ? PageDetailParcoursArguments(
                                  InfosCarteParcours.fromParcours(
                                      parcoursMoment),
                                  true,
                                  false,
                                )
                              : PageDetailParcoursArguments(
                                  InfosCarteParcours.fromScenarise(
                                      parcoursScenarises![0]),
                                  false,
                                  true,
                                )),
                    );
                  },
                  couleurMusee: AppCouleurs.principale,
                  infos: state.isParcoursScenariseSelected
                      ? InfosCarteParcours.fromScenarise(parcoursScenarises![0])
                      : InfosCarteParcours.fromParcours(parcoursMoment),
                  tags: (state.isParcoursScenariseSelected
                      ? parcoursScenarises![0].tags
                      : ['Parcours du moment']),
                  isParcoursScenarise: state.isParcoursScenariseSelected,
                ),
              ),
              if (!state.isParcoursScenariseSelected)
                SizedBox(
                  height: AppEspacements.tailleParcoursMoment,
                  width: AppEspacements.tailleCaseParcours,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      for (final Parcours parcours
                          in parcoursLaterauxTabletteClassiques)
                        SizedBox(
                          height: AppEspacements.tailleCaseParcours,
                          width: AppEspacements.tailleCaseParcours,
                          child: CarteParcours(
                            callback: () {
                              BlocProvider.of<ParcoursCubit>(context)
                                  .lancerParcours(parcours.id, musee,
                                      state.isParcoursScenariseSelected);
                              unawaited(
                                Navigator.of(context).pushNamed(
                                    '/page_details_parcours',
                                    arguments: !state
                                            .isParcoursScenariseSelected
                                        ? PageDetailParcoursArguments(
                                            InfosCarteParcours.fromParcours(
                                                parcours),
                                            false,
                                            false,
                                          )
                                        : PageDetailParcoursArguments(
                                            InfosCarteParcours.fromScenarise(
                                                parcoursScenarises![0]),
                                            false,
                                            true,
                                          )),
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
          if (parcoursGrilleTabletteClassiques.isNotEmpty &&
              !state.isParcoursScenariseSelected)
            Column(
              children: <Widget>[
                SizedBox(height: AppEspacements.espacementGrille),
                GridView.builder(
                  itemCount: parcoursGrilleTabletteClassiques.length,
                  shrinkWrap: true,
                  // Permet de fixer la grille dans la page
                  physics: const ClampingScrollPhysics(),
                  // Permet de fixer la grille dans la page
                  itemBuilder: (final BuildContext context, final int index) =>
                      parcoursLaterauxTabletteClassiques
                              .contains(parcoursGrilleTabletteClassiques[index])
                          ? Container()
                          : CarteParcours(
                              callback: () {
                                BlocProvider.of<ParcoursCubit>(context)
                                    .lancerParcours(
                                  parcoursGrilleTabletteClassiques[index].id,
                                  musee,
                                  state.isParcoursScenariseSelected,
                                );
                                unawaited(
                                  Navigator.of(context).pushNamed(
                                      '/page_details_parcours',
                                      arguments: !state
                                              .isParcoursScenariseSelected
                                          ? PageDetailParcoursArguments(
                                              InfosCarteParcours.fromParcours(
                                                  parcoursGrilleTabletteClassiques[
                                                      index]),
                                              false,
                                              false,
                                            )
                                          : PageDetailParcoursArguments(
                                              InfosCarteParcours.fromScenarise(
                                                  parcoursScenarises![0]),
                                              false,
                                              true,
                                            )),
                                );
                              },
                              imageFond:
                                  parcoursGrilleTabletteClassiques[index].image,
                              nomParcours:
                                  parcoursGrilleTabletteClassiques[index].titre,
                              nbOeuvre: parcoursGrilleTabletteClassiques[index]
                                  .oeuvres
                                  .length,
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
    });
  }
}
