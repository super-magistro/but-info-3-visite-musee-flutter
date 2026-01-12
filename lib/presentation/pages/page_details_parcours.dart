import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_parcours_detaillee.dart';
import 'package:visite_musee/presentation/widgets/molecules/lancement_parcours_conversation.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_detail_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';
import 'package:visite_musee/utils/page_de_base.dart';

import '../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';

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
  final bool isAlerteActive = false;

  @override
  State<PageDetailsParcours> createState() => _PageDetailsParcoursConversationState();
}

  class _PageDetailsParcoursConversationState extends State<PageDetailsParcours> {
  //alerte is displayed when the widget is loaded
  bool isAlerteActive = false;
  late bool aGagneLocal;

  @override
  void initState() {
  super.initState();
  }

  @override
  State<PageDetailsParcours> createState() => _PageDetailsParcoursConversationState();
}

  class _PageDetailsParcoursConversationState extends State<PageDetailsParcours> {
  //alerte is displayed when the widget is loaded
  bool isAlerteActive = false;
  late bool aGagneLocal;

  @override
  void initState() {
  super.initState();
  }

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ParcoursCubit, ParcoursState>(
        builder:
            (final BuildContext context, final ParcoursState parcoursState) {
          if (parcoursState is! ParcoursEnCoursState) {
            return const SizedBox();
          }
          return Calque(
              alerteActive: isAlerteActive,
              nomImage: 'zarafa_introduction_enquête.png',
              texteAlerte: 'Oh nan !\nWilson s\'est fait enlever !',
              onTap: () {
                // Shut the displayed pop-up to reveal the summary of the parcours
                if (isAlerteActive) {
                  setState(() {
                    isAlerteActive = false;
                  });
                }
              },
              body: PageDeBase(
            sansMarge: true,
            sansMenu: true,
            children: <Widget>[
              FutureBuilder<String>(
                  future: widget.infos.imagePath,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const SizedBox();
                    } else {
                      return ImageParcoursDetaillee(
                        nomParcours: widget.infos.titre,
                        image: snapshot.data!,
                        nombreOeuvre: widget.infos.nombreEtapesOuOeuvres,
                        duree: widget.infos.nombreEtapesOuOeuvres,
                      );
                    }
                  }),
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
                        description: widget.infos.descriptionLongue,
                        oeuvres: parcoursState.parcours.oeuvres,
                        setAlerteActive: () {
                          setState(() {
                            isAlerteActive = true;  // Affiche le calque
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ));
        },
      );
}
