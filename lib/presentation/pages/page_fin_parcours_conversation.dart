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
// IMPORTANT : Importe ta page CameraScreen ici
import 'package:visite_musee/presentation/pages/camera_screen.dart';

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
  State<PageFinParcoursConversation> createState() => _PageFinParcoursConversationState();
}

class _PageFinParcoursConversationState extends State<PageFinParcoursConversation> {
  bool isAlerteActive = false;
  late bool aGagneLocal;

  @override
  void initState() {
    super.initState();
    aGagneLocal = widget.aGagne;
  }

  // --- NOUVELLE FONCTION : OUVERTURE CAMERA ---
  void _ouvrirCamera() {
    // Tu peux définir ici quel cadre utiliser selon le parcours
    // Par exemple, si le titre contient "Zarafa", on met le cadre Zarafa
    String cadreAsset = 'assets/parcours_scenarises/cadre_photo_assets/cadre_recompense_parcours_test.png';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          frameAssetPath: cadreAsset,
          nomParcours: widget.parcours.titre,
          nomMusee: "Museum La Rochelle", // À adapter selon tes données
        ),
      ),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final String imageZarafa = aGagneLocal
        ? 'zarafa_outro_win.png'
        : 'zarafa_outro_lose.png';

    final String texteZarafa = aGagneLocal
        ? 'Bravo !\nEnquête résolue avec succès !'
        : 'Oh non !\nPeut-être la prochaine fois...';

    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (final BuildContext context, final ParcoursState parcoursState) {
        if (parcoursState is! ParcoursEnCoursState) {
          return const SizedBox();
        }

        return Calque(
          alerteActive: isAlerteActive,
          nomImage: imageZarafa,
          texteAlerte: texteZarafa,
          onTap: () {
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
              // 1. Image du haut
              ImageParcoursDetaillee(
                nomParcours: widget.parcours.titre,
                image: widget.parcours.image,
                nombreOeuvre: widget.parcours.oeuvres.length,
                duree: int.parse(widget.parcours.duree),
              ),

              // 2. Bouton retour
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

              // 3. Zone du bas (Noire)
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
                      // --- MODIFICATION ICI : STACK POUR AJOUTER LES BOUTONS ---
                      child: Stack(
                        children: [
                          // A. La conversation (avec padding en bas pour ne pas être caché par les boutons)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 80.0),
                            child: FinParcoursConversation(
                              nomParcours: widget.parcours.titre,
                              parcoursSuggere: widget.parcoursSuggere,
                              context: context,
                              onResultatEnigme: (resultat) {
                                setState(() {
                                  aGagneLocal = resultat;
                                  isAlerteActive = true;
                                });
                              },
                            ),
                          ),

                          // B. La barre de boutons du bas (Style Page 3)
                          Positioned(
                            bottom: 20,
                            left: 20,
                            right: 20,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Bouton "Page d'accueil"
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFC91A6E), // Rose fuchsia
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  ),
                                  onPressed: () {
                                    Navigator.popUntil(context, (route) => route.isFirst);
                                  },
                                  child: const Text(
                                    "Page d'accueil",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),

                                // Bouton "Récompense" (Icone centrale)
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2C2C2C), // Gris foncé
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.crop_free, color: Colors.white), // Icône cadre
                                    onPressed: () {
                                      // Logique récompense ici
                                    },
                                  ),
                                ),

                                // Bouton "Photo" (Rond rose avec appareil photo)
                                FloatingActionButton(
                                  heroTag: "btn_photo_final",
                                  backgroundColor: const Color(0xFFC91A6E), // Rose fuchsia
                                  onPressed: _ouvrirCamera, // Appel de la fonction camera
                                  child: const Icon(Icons.camera_alt, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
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