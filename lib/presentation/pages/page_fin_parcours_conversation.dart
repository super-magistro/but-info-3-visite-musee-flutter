import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/molecules/fin_parcours_conversation.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_parcours_detaillee.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_detail_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';
import 'package:visite_musee/utils/page_de_base.dart';

class PageFinParcoursConversation extends StatefulWidget {
  const PageFinParcoursConversation({
    required this.parcours,
    required this.parcoursSuggere,
    required this.aGagne,
    super.key,
  });

  final Parcours parcours;
  final Parcours? parcoursSuggere;
  final bool aGagne;

  @override
  State<PageFinParcoursConversation> createState() =>
      _PageFinParcoursConversationState();
}

class _PageFinParcoursConversationState
    extends State<PageFinParcoursConversation> {
  //alerte is displayed when the widget is loaded
  bool isAlerteActive = false;
  late bool aGagneLocal;

  @override
  void initState() {
    super.initState();
    // On initialise avec la valeur passée par le constructeur par défaut
    aGagneLocal = widget.aGagne;
  }

  @override
  Widget build(final BuildContext context) {
    final String imageZarafa = aGagneLocal
        ? 'zarafa_outro_win.png' // Happy picture
        : 'zarafa_outro_lose.png'; // Sad picture

    final String texteZarafa = aGagneLocal
        ? 'Bravo !\nEnquête résolue avec succès !'
        : 'Oh non !\nPeut-être la parochaine fois...';

    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (final BuildContext context, final ParcoursState parcoursState) {
        if (parcoursState is! ParcoursEnCoursState) {
          return const SizedBox();
        }
        // wrap the whole thing in Calque
        return Calque(
          alerteActive: isAlerteActive,
          nomImage: imageZarafa,
          texteAlerte: texteZarafa,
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
              ImageParcoursDetaillee(
                nomParcours: widget.parcours.titre,
                image: widget.parcours.image,
                nombreOeuvre: widget.parcours.oeuvres.length,
                duree: int.parse(widget.parcours.duree),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: AppEspacements.petit,
                  left: AppEspacements.normal,
                ),
                child: BoutonRetour(
                  onTap: () async {
                    Navigator.pop(context);
                  },
                ),
              ),
              Positioned(
                bottom: 0,
                child: Column(
                  children: <Widget>[
                    TitreDetailParcours(
                      titre: widget.parcours.titre,
                      nbOeuvre: widget.parcours.oeuvres.length,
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
                      child: FinParcoursConversation(
                        nomParcours: widget.parcours.titre,
                        parcoursSuggere: widget.parcoursSuggere,
                        context: context,
                        onResultatEnigme: (resultat) {
                          setState(() {
                            aGagneLocal =
                                resultat; // Met à jour l'image de Zarafa
                            isAlerteActive = true; // Affiche le calque
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
