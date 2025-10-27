import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_parcours_detaillee.dart';
import 'package:visite_musee/presentation/widgets/molecules/lancement_parcours_conversation.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_detail_parcours.dart';
import 'package:visite_musee/utils/page_de_base.dart';

class PageDetailsParcours extends StatelessWidget {
  const PageDetailsParcours({
    required this.parcours,
    this.estParcoursDuMoment = false,
    super.key,
  });

  final bool estParcoursDuMoment;

  final Parcours parcours;

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ParcoursCubit, ParcoursState>(
        builder:
            (final BuildContext context, final ParcoursState parcoursState) {
          if (parcoursState is! ParcoursEnCoursState) {
            return const SizedBox();
          }
          return PageDeBase(
            sansMarge: true,
            sansMenu: true,
            children: <Widget>[
              ImageParcoursDetaillee(
                nomParcours: parcours.titre,
                image: parcours.image,
                nombreOeuvre: parcours.oeuvres.length,
                duree: int.parse(parcours.duree),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: AppEspacements.petit,
                  left: AppEspacements.normal,
                ),
                child: SafeArea(
                  child: BoutonRetour(
                    onTap: () async {
                      BlocProvider.of<ParcoursCubit>(context)
                          .reinitialiserParcours();
                      await Navigator.popAndPushNamed(context, '/page_accueil');
                    },
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TitreDetailParcours(
                      estParcoursDuMoment: estParcoursDuMoment,
                      titre: parcours.titre,
                      nbOeuvre: parcours.oeuvres.length,
                    ),
                    Container(
                      height: MediaQuery.of(context).size.height * 0.66,
                      width: MediaQuery.of(context).size.width,
                      decoration: const BoxDecoration(
                        color: AppCouleurs.noir,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                      ),
                      child: LancementParcoursConversation(
                        description: parcours.description,
                        oeuvres: parcoursState.parcours.oeuvres,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
}
