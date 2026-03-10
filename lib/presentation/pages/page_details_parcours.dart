import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_parcours_detaillee.dart';
import 'package:visite_musee/presentation/widgets/molecules/lancement_parcours_conversation.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_detail_parcours.dart';
import 'package:visite_musee/utils/page_de_base.dart';

import '../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../../routes/app_router.dart';

class PageDetailsParcours extends StatefulWidget {
  const PageDetailsParcours({
    required this.infos,
    this.estParcoursDuMoment = false,
    required this.isParcoursScenarise,
    super.key,
  });

  final bool estParcoursDuMoment;
  final InfosCarteParcours infos;
  final bool isParcoursScenarise;

  @override
  State<PageDetailsParcours> createState() => _PageDetailsParcoursState();
}

class _PageDetailsParcoursState extends State<PageDetailsParcours> {
  bool isAlerteActive = false;
  late bool aGagneLocal;

  @override
  void initState() {
    super.initState();

    /* launch of the stopwatch */
    BlocProvider.of<ParcoursCubit>(context).startTimer();
  }

  @override
  Widget build(final BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (final BuildContext context, final ParcoursState parcoursState) {
        if (parcoursState is! ParcoursEnCoursState) {
          return Scaffold(
            backgroundColor: AppCouleurs.noir,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 20),
                  Text("Chargement du parcours...",
                      style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
          );
        }

        return PageDeBase(
          sansMarge: true,
          sansMenu: true,
          children: <Widget>[
            ImageParcoursDetaillee(
              nomParcours: widget.infos.titre,
              image: widget.infos.imagePath,
              nombreOeuvre: widget.infos.nombreEtapesOuOeuvres,
              duree: widget.infos.nombreEtapesOuOeuvres,
            ),
            Padding(
              padding: EdgeInsets.only(
                top: AppEspacements.petit,
                left: AppEspacements.normal,
              ),
              child: SafeArea(
                child: BoutonRetour(
                  onTap: () async {
                    /* je reset le timer si je pars pour pas mettre la d*/
                    BlocProvider.of<ParcoursCubit>(context).resetTimer();
                    context.read<ParcoursCubit>().reinitialiserParcours();
                    Navigator.pop(context);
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
                    estParcoursDuMoment: widget.estParcoursDuMoment,
                    titre: widget.infos.titre,
                    nbOeuvre: widget.infos.nombreEtapesOuOeuvres,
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
                      infos: widget.infos,
                      description: (widget.isParcoursScenarise)
                          ? widget.infos.descriptionCourte
                          : widget.infos.descriptionLongue,
                      oeuvres: parcoursState.parcours.listeOeuvres,
                      isParcoursScenarise: widget.isParcoursScenarise,
                      setAlerteActive: () {
                        Navigator.of(context).pushNamed(
                          '/page_oeuvre_conversation',
                          arguments: PageDetailParcoursArguments(
                            widget.infos,
                            widget.estParcoursDuMoment,
                            widget.isParcoursScenarise,
                          ),
                        );
                      },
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
}
