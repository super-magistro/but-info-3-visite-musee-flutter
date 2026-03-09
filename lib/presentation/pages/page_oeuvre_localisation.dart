import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_cest_parti.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_pages.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_quitter_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/info_parcours_en_cours.dart';
import 'package:visite_musee/presentation/widgets/organismes/infos_localisation_oeuvre.dart';

class PageOeuvreLocalisation extends StatelessWidget {
  const PageOeuvreLocalisation({
    required this.musee,
    Key? key,
  }) : super(key: key);
  final Musee musee;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, parcoursState) {
        if (parcoursState is ParcoursEnCoursState) {
          return LayoutBuilder(
            builder:
                (BuildContext context, BoxConstraints viewportConstraints) {
              return Container(
                constraints:
                    BoxConstraints(minHeight: viewportConstraints.maxHeight),
                key: const Key('main-container'),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: ImageStockage(
                      parcoursState
                          .parcours
                          .listeOeuvres[parcoursState.oeuvreActuelle]
                          .oeuvre!
                          .imageLocalisation!,
                    ),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.grey[600]!,
                      BlendMode.modulate,
                    ),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: AppEspacements.normal,
                      right: AppEspacements.normal,
                      top: AppEspacements.tresPetit,
                      bottom: AppEspacements.normal,
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InfoParcoursEnCours(
                              nomParcours: parcoursState.parcours.titre,
                              couleurTexte: AppCouleurs.blanc,
                            ),
                            const BoutonPages(
                              icone: Icons.qr_code,
                              chemin: '/scan',
                              couleurIcone: AppCouleurs.blanc,
                              taille: 28,
                            ),
                            const BoutonQuitterParcours(),
                          ],
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: SingleChildScrollView(
                              child: InfosLocalisationOeuvre(
                                nbOeuvresParcours: parcoursState
                                    .parcours.listeOeuvres.length
                                    .toString(),
                                oeuvre: parcoursState.parcours
                                    .listeOeuvres[parcoursState.oeuvreActuelle],
                                indexOeuvreActuelle:
                                    (parcoursState.oeuvreActuelle + 1)
                                        .toString(),
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: BoutonCestParti(
                            contenuTexte: "J'AI TROUVÉ",
                            couleurMusee: AppCouleurs.principale,
                            alignement: Alignment.bottomRight,
                            onTap: () => {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/page_info_oeuvre',
                                (route) => false,
                              ),
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }
        return const Center(
          child: Text("Erreur lors du chargement de l'oeuvre"),
        );
      },
    );
  }
}
