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
import '../../../domain/viewmodels/parcours_interface.dart';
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
    return BlocBuilder<ParcoursScenariseCubit, ParcoursScenariseState>(
      builder: (context, state) {
        final bool isScenarise = state.isParcoursScenariseSelected;

        final ParcoursInterface parcoursVedette;
        final List<ParcoursInterface> parcoursGrille = [];

        if (isScenarise &&
            parcoursScenarises != null &&
            parcoursScenarises!.isNotEmpty) {
          // Mode Scénarisé : Le 1er en vedette, le reste en grille
          parcoursVedette = parcoursScenarises![0] as ParcoursInterface;
          if (parcoursScenarises!.length > 1) {
            parcoursGrille.addAll(
                parcoursScenarises!.sublist(1).cast<ParcoursInterface>());
          }
        } else {
          // Mode Classique : Le parcours du moment en vedette, le reste en grille
          parcoursVedette = parcoursMoment as ParcoursInterface;
          for (final p in parcours) {
            if (p.id != parcoursMoment.id) {
              parcoursGrille.add(p as ParcoursInterface);
            }
          }
        }

        return Column(
          children: <Widget>[
            // Toggle de sélection
            if (parcoursScenarises != null && parcoursScenarises!.isNotEmpty)
              ToggleTypesParcours(
                isParcoursScenarisesSelected: isScenarise,
                isDeviceTablet: false,
              ),

            SizedBox(height: AppEspacements.espacementGrille),

            Align(
              alignment: Alignment.topLeft,
              child: CarteParcoursDetaillee(
                onClick: () => _naviguerVersDetail(
                    context, parcoursVedette, isScenarise, true),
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

            SizedBox(height: AppEspacements.espacementGrille),

            if (parcoursGrille.isNotEmpty)
              GridView.builder(
                itemCount: parcoursGrille.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppEspacements.espacementGrille,
                  mainAxisSpacing: AppEspacements.espacementGrille,
                ),
                itemBuilder: (context, index) {
                  final p = parcoursGrille[index];
                  return CarteParcours(
                    callback: () =>
                        _naviguerVersDetail(context, p, isScenarise, false),
                    imageFond: p.imageParcours,
                    nomParcours: p.titre,
                    nbOeuvre: p.listeOeuvres.length,
                    isParcoursScenarise: isScenarise,
                    infos: isScenarise
                        ? InfosCarteParcours.fromScenarise(
                        p as ParcoursScenarise)
                        : InfosCarteParcours.fromParcours(
                        p as Parcours),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  void _naviguerVersDetail(
    BuildContext context,
    ParcoursInterface p,
    bool isScenarise,
    bool isVedette,
  ) {
    context
        .read<ParcoursCubit>()
        .lancerParcours(p.idUnique, musee, isScenarise);

    Navigator.of(context).pushNamed(
      '/page_details_parcours',
      arguments: PageDetailParcoursArguments(
        isScenarise
            ? InfosCarteParcours.fromScenarise(p as ParcoursScenarise)
            : InfosCarteParcours.fromParcours(p as Parcours),
        !isScenarise && isVedette,
        isScenarise,
      ),
    );
  }
}
