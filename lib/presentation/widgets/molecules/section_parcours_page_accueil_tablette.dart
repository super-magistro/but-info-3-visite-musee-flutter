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
import '../../../domain/viewmodels/parcours_interface.dart';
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
    return BlocBuilder<ParcoursScenariseCubit, ParcoursScenariseState>(
      builder: (context, state) {
        final bool isScenarise = state.isParcoursScenariseSelected;

        final List<ParcoursInterface> parcoursLateraux = [];
        final List<ParcoursInterface> parcoursGrille = [];

        if (isScenarise && parcoursScenarises != null) {
          for (int i = 1; i < parcoursScenarises!.length; i++) {
            if (parcoursLateraux.length < 2) {
              parcoursLateraux.add(parcoursScenarises![i]);
            } else {
              parcoursGrille.add(parcoursScenarises![i]);
            }
          }
        } else {
          for (final Parcours unParcours in parcours) {
            if (unParcours.id != parcoursMoment.id) {
              if (parcoursLateraux.length < 2) {
                parcoursLateraux.add(unParcours);
              } else {
                parcoursGrille.add(unParcours);
              }
            }
          }
        }
        final ParcoursInterface parcoursVedette =
            (isScenarise && parcoursScenarises!.isNotEmpty)
                ? parcoursScenarises![0]
                    as ParcoursInterface // On force le type ici
                : parcoursMoment as ParcoursInterface; // Et ici

        return Column(
          children: <Widget>[
            if (parcoursScenarises != null && parcoursScenarises!.isNotEmpty)
              ToggleTypesParcours(
                isParcoursScenarisesSelected: isScenarise,
                isDeviceTablet: true,
              ),
            SizedBox(height: AppEspacements.espacementGrille),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                SizedBox(
                  width: AppEspacements.tailleParcoursMoment,
                  height: AppEspacements.tailleParcoursMoment,
                  child: CarteParcoursDetaillee(
                    onClick: () {
                      context.read<ParcoursCubit>().lancerParcours(
                            parcoursVedette.idUnique,
                            musee,
                            isScenarise,
                          );
                      Navigator.of(context).pushNamed(
                        '/page_details_parcours',
                        arguments: PageDetailParcoursArguments(
                          isScenarise
                              ? InfosCarteParcours.fromScenarise(
                                  parcoursVedette as ParcoursScenarise)
                              : InfosCarteParcours.fromParcours(
                                  parcoursVedette as Parcours),
                          !isScenarise, // isParcoursDuMoment
                          isScenarise,
                        ),
                      );
                    },
                    couleurMusee: AppCouleurs.principale,
                    infos: isScenarise
                        ? InfosCarteParcours.fromScenarise(
                            parcoursVedette as ParcoursScenarise)
                        : InfosCarteParcours.fromParcours(
                            parcoursVedette as Parcours),
                    tags: isScenarise
                        ? (parcoursVedette as ParcoursScenarise).tags
                        : ['Parcours du moment'],
                    isParcoursScenarise: isScenarise,
                  ),
                ),
                if (parcoursLateraux.isNotEmpty)
                  SizedBox(
                    height: AppEspacements.tailleParcoursMoment,
                    width: AppEspacements.tailleCaseParcours,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        for (final parcours in parcoursLateraux)
                          _buildPetiteCarte(
                              context, parcours, isScenarise, musee),
                      ],
                    ),
                  ),
              ],
            ),
            if (parcoursGrille.isNotEmpty)
              Column(
                children: <Widget>[
                  SizedBox(height: AppEspacements.espacementGrille),
                  GridView.builder(
                    itemCount: parcoursGrille.length,
                    shrinkWrap: true,
                    physics: const ClampingScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: AppEspacements.espacementGrille,
                      mainAxisSpacing: AppEspacements.espacementGrille,
                    ),
                    itemBuilder: (context, index) => _buildPetiteCarte(
                      context,
                      parcoursGrille[index],
                      isScenarise,
                      musee,
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _buildPetiteCarte(BuildContext context, ParcoursInterface p,
      bool isScenarise, Musee musee) {
    return SizedBox(
      height: AppEspacements.tailleCaseParcours,
      width: AppEspacements.tailleCaseParcours,
      child: CarteParcours(
        callback: () {
          context
              .read<ParcoursCubit>()
              .lancerParcours(p.idUnique, musee, isScenarise);
          Navigator.of(context).pushNamed(
            '/page_details_parcours',
            arguments: PageDetailParcoursArguments(
              isScenarise
                  ? InfosCarteParcours.fromScenarise(p as ParcoursScenarise)
                  : InfosCarteParcours.fromParcours(p as Parcours),
              false,
              isScenarise,
            ),
          );
        },
        imageFond: p.imageParcours,
        nomParcours: p.titre,
        nbOeuvre: p.listeOeuvres.length,
        isParcoursScenarise: isScenarise,
        infos: isScenarise
            ? InfosCarteParcours.fromScenarise(p as ParcoursScenarise)
            : InfosCarteParcours.fromParcours(p as Parcours),
      ),
    );
  }
}
