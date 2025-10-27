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

class SectionParcoursPageAccueilTelephone extends StatelessWidget {
  const SectionParcoursPageAccueilTelephone({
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
    final List<Parcours> parcoursGrilleMobile = <Parcours>[];

    for (final Parcours unParcours in parcours) {
      if (unParcours.id != parcoursMoment.id) {
        parcoursGrilleMobile.add(unParcours);
      }
    }

    return Column(
      children: <Widget>[
        Align(
          alignment: Alignment.topLeft,
          child: CarteParcoursDetaillee(
            onClick: () async {
              BlocProvider.of<ParcoursCubit>(context)
                  .lancerParcours(parcoursMoment.id, musee);
              await Navigator.of(context).pushNamed(
                '/page_details_parcours',
                arguments: PageDetailParcoursArguments(
                  parcoursMoment,
                  true,
                ),
              );
            },
            couleurMusee: AppCouleurs.principale,
            parcours: parcoursMoment,
          ),
        ),
        SizedBox(
          height: AppEspacements.espacementGrille,
        ),
        GridView.builder(
          itemCount: parcoursGrilleMobile.length,
          shrinkWrap: true,
          // Permet de fixer la grille dans la page
          physics: const NeverScrollableScrollPhysics(),
          // Permet de fixer la grille dans la page
          itemBuilder: (final BuildContext context, final int index) {
            if (parcoursGrilleMobile[index].id == parcoursMoment.id) {
              return Container(); // Exclure le parcours du moment
            } else {
              return CarteParcours(
                callback: () async {
                  BlocProvider.of<ParcoursCubit>(context)
                      .lancerParcours(parcoursGrilleMobile[index].id, musee);
                  await Navigator.of(context).pushNamed(
                    '/page_details_parcours',
                    arguments: PageDetailParcoursArguments(
                      parcoursGrilleMobile[index],
                      false,
                    ),
                  );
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
  }
}
