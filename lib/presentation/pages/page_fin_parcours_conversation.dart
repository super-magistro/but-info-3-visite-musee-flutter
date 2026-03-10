import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/cadre_storage_service.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/repository/notation_repository.dart';
import 'package:visite_musee/domain/viewmodels/parcours_interface.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/pages/camera_screen.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/molecules/bulle_recompense.dart';
import 'package:visite_musee/presentation/widgets/molecules/fin_parcours_conversation.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_parcours_detaillee.dart';
import 'package:visite_musee/presentation/widgets/molecules/selecteur_note.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_detail_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/barre_actions_fin_parcours.dart';
import 'package:visite_musee/utils/page_de_base.dart';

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
  late bool aGagneLocal;
  bool afficherBulleRecompense = false;
  double _note = 0;
  bool _dejaNote = false;

  @override
  void initState() {
    super.initState();
    // On initialise directement avec le résultat passé en paramètre de la page
    aGagneLocal = widget.aGagne;
  }

  void _showPopupNotation() {
    showDialog(
      context: context,
      builder: (context) {
        double tempNote = _note > 0 ? _note : 2.5;
        return StatefulBuilder(
          builder: (context, setPopupState) {
            return AlertDialog(
              backgroundColor: AppCouleurs.noir,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Texte(
                contenu: "Noter le parcours",
                taille: AppPolices.boutonTexte1,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  SelecteurNote(
                    note: tempNote,
                    tailleEtoiles: 40,
                    onNoteChanged: (val) {
                      setPopupState(() => tempNote = val);
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Annuler",
                      style: TextStyle(color: Colors.grey[400])),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppCouleurs.principale,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    _validerNote(tempNote);
                    Navigator.pop(context);
                  },
                  child: const Text("Valider",
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _validerNote(double noteChoisie) {
    final int temps = BlocProvider.of<ParcoursCubit>(context).stopTimer();

    setState(() {
      _note = noteChoisie;
      _dejaNote = true;
    });

    NotationRepository().sauvegarderNote(
      parcoursId: widget.parcours.idUnique.toString(),
      note: noteChoisie,
      temps: temps.toDouble(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Merci pour votre note !')),
    );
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

        return PageDeBase(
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
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 80.0),
                            child: FinParcoursConversation(
                              nomParcours: widget.parcours.titre,
                              parcoursSuggere: widget.parcoursSuggere,
                              context: context,
                              onResultatEnigme: (resultat) async {
                                setState(() {
                                  aGagneLocal = resultat;
                                  isAlerteActive = true;
                                  if (aGagneLocal) {
                                    afficherBulleRecompense = true;
                                  }
                                });

                                if (aGagneLocal &&
                                    widget.cadrePhotoRoute != null) {
                                  await CadreStorageService
                                      .ajouterCadreDebloque(
                                          widget.cadrePhotoRoute!);
                                }
                              });

                              // Sauvegarde du cadre définitivement dans le téléphone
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
                            child: BarreActionsFinParcours(
                              isRated: _dejaNote,
                              onNoterPressed: _showPopupNotation,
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
