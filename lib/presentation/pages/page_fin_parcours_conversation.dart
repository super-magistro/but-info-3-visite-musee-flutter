import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/viewmodels/parcours_interface.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/pages/camera_screen.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/molecules/bulle_recompense.dart';
import 'package:visite_musee/presentation/widgets/molecules/fin_parcours_conversation.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_parcours_detaillee.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_detail_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/barre_actions_fin_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';
import 'package:visite_musee/utils/page_de_base.dart';

// ⚠️ AJOUTE LE BON CHEMIN D'IMPORT VERS TON SERVICE ICI :
import 'package:visite_musee/domain/models/cadre_storage_service.dart';

class PageFinParcoursConversation extends StatefulWidget {
  const PageFinParcoursConversation({
    this.cadrePhotoRoute,
    required this.parcours,
    required this.parcoursSuggere,
    required this.aGagne,
    super.key,
  });

  final ParcoursInterface parcours;
  final Parcours? parcoursSuggere;
  final bool aGagne;
  final String? cadrePhotoRoute;

  @override
  State<PageFinParcoursConversation> createState() =>
      _PageFinParcoursConversationState();
}

class _PageFinParcoursConversationState
    extends State<PageFinParcoursConversation> {
  bool isAlerteActive = false;
  late bool aGagneLocal;
  bool afficherBulleRecompense = false;

  @override
  void initState() {
    super.initState();
    aGagneLocal = false;
  }

  void _ouvrirCamera() {
    String? cadreAsset;

    if (aGagneLocal) {
      cadreAsset = widget.cadrePhotoRoute;
    }

    if (mounted && afficherBulleRecompense) {
      setState(() {
        afficherBulleRecompense = false;
      });
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraScreen(
          frameAssetPath: cadreAsset,
          nomParcours: widget.parcours.titre,
          nomMusee: "Museum La Rochelle",
        ),
      ),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final String imageZarafa =
    aGagneLocal ? 'zarafa_outro_win.png' : 'zarafa_outro_lose.png';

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
              setState(() => isAlerteActive = false);
            }
          },
          body: PageDeBase(
            sansMarge: true,
            sansMenu: true,
            children: <Widget>[
              ImageParcoursDetaillee(
                nomParcours: widget.parcours.titre,
                image: widget.parcours.imageParcours,
                nombreOeuvre: widget.parcours.listeOeuvres.length,
                duree: widget.parcours.dureeParcours,
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: AppEspacements.petit,
                  left: AppEspacements.normal,
                ),
                child: BoutonRetour(
                  onTap: () async => Navigator.pop(context),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Column(
                  children: <Widget>[
                    TitreDetailParcours(
                      titre: widget.parcours.titre,
                      nbOeuvre: widget.parcours.listeOeuvres.length,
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
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 80.0),
                            child: FinParcoursConversation(
                              nomParcours: widget.parcours.titre,
                              parcoursSuggere: widget.parcoursSuggere,
                              context: context,
                              // NOUVEAU : On passe cette fonction en async
                              onResultatEnigme: (resultat) async {
                                setState(() {
                                  aGagneLocal = resultat;
                                  isAlerteActive = true;
                                  if (aGagneLocal) {
                                    afficherBulleRecompense = true;
                                  }
                                });

                                // NOUVEAU : Sauvegarde du cadre définitivement dans le téléphone
                                if (aGagneLocal && widget.cadrePhotoRoute != null) {
                                  await CadreStorageService.ajouterCadreDebloque(
                                      widget.cadrePhotoRoute!);
                                }
                              },
                            ),
                          ),
                          Positioned(
                            bottom: 20,
                            left: 20,
                            right: 20,
                            child: BarreActionsFinParcours(
                              onHomePressed: () {
                                Navigator.pushNamedAndRemoveUntil(
                                    context, '/page_accueil', (route) => false);
                              },
                              onCameraPressed: _ouvrirCamera,
                            ),
                          ),
                          if (afficherBulleRecompense &&
                              widget.cadrePhotoRoute != null)
                            Positioned(
                              bottom: 85,
                              right: 20,
                              child: BulleRecompense(
                                imagePath: widget.cadrePhotoRoute!,
                                onTap: _ouvrirCamera,
                                onClose: () {
                                  setState(
                                          () => afficherBulleRecompense = false);
                                },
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