import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcoursScenarise/parcoursScenarise_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/carte_parcours.dart';
import 'package:visite_musee/routes/app_router.dart';

import '../../../domain/models/parcours_scenarise.dart';
import '../../cubit/parcoursScenarise/parcoursScenarise_state.dart';
import '../organismes/carte_parcours_detaillee.dart';
import '../organismes/toggle_types_parcours.dart';

class SectionParcoursPageAccueilTelephone extends StatelessWidget {
  const SectionParcoursPageAccueilTelephone({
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
    final List<Parcours> parcoursGrilleMobile = <Parcours>[];

    for (final Parcours unParcours in parcours) {
      if (unParcours.id != parcoursMoment.id) {
        parcoursGrilleMobile.add(unParcours);
      }
    }
    return BlocBuilder<ParcoursScenariseCubit, ParcoursScenariseState>(
        builder: (context, state) {
      return Column(
        children: <Widget>[
          if (parcoursScenarises!.isNotEmpty)
            ToggleTypesParcours(
              isParcoursScenarisesSelected: state.isParcoursScenariseSelected,
              isDeviceTablet: false,
            ),
          SizedBox(
            height: AppEspacements.espacementGrille,
          ),
          Align(
            alignment: Alignment.topLeft,
            child: CarteParcoursDetaillee(
              onClick: () async {
                final String aLancer = !state.isParcoursScenariseSelected
                    ? parcoursMoment.id
                    : parcoursScenarises![0].id.toString();
                BlocProvider.of<ParcoursCubit>(context).lancerParcours(
                    aLancer, musee, state.isParcoursScenariseSelected);
                await Navigator.of(context).pushNamed('/page_details_parcours',
                    arguments: !state.isParcoursScenariseSelected
                        ? PageDetailParcoursArguments(
                            InfosCarteParcours.fromParcours(parcoursMoment),
                            true,
                            false,
                          )
                        : PageDetailParcoursArguments(
                            InfosCarteParcours.fromScenarise(
                                parcoursScenarises![0]),
                            false,
                            true,
                          ));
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
              height: AppEspacements.espacementGrille,
            ),
          if (!state.isParcoursScenariseSelected)
            GridView.builder(
              itemCount: parcoursGrilleMobile.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (final BuildContext context, final int index) {
                if (parcoursGrilleMobile[index].id == parcoursMoment.id) {
                  return Container();
                } else {
                  return CarteParcours(
                    callback: () async {
                      final String aLancer = !state.isParcoursScenariseSelected
                          ? parcoursGrilleMobile[index].id
                          : parcoursScenarises![0].id.toString();
                      BlocProvider.of<ParcoursCubit>(context).lancerParcours(
                          aLancer, musee, state.isParcoursScenariseSelected);
                      await Navigator.of(context)
                          .pushNamed('/page_details_parcours',
                              arguments: !state.isParcoursScenariseSelected
                                  ? PageDetailParcoursArguments(
                                      InfosCarteParcours.fromParcours(
                                          parcoursGrilleMobile[index]),
                                      false,
                                      false,
                                    )
                                  : PageDetailParcoursArguments(
                                      InfosCarteParcours.fromScenarise(
                                          parcoursScenarises![0]),
                                      false,
                                      true,
                                    ));
                    },
                    imageFond: parcoursGrilleMobile[index].image,
                    nomParcours: parcoursGrilleMobile[index].titre,
                    nbOeuvre: parcoursGrilleMobile[index].oeuvres.length,
                  );
                }
              },
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppEspacements.espacementGrille,
                mainAxisSpacing: AppEspacements.espacementGrille,
              ),
            ),
        ],
      );
    });
  }
}
