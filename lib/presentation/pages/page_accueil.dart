import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/vertical_space.dart';
import 'package:visite_musee/presentation/widgets/molecules/menu_lateral.dart';
import 'package:visite_musee/presentation/widgets/organismes/bandeau_explication_visite_libre.dart';
import 'package:visite_musee/presentation/widgets/organismes/bienvenue_musee.dart';
import 'package:visite_musee/presentation/widgets/organismes/grille_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';
import 'package:visite_musee/presentation/widgets/atomes/response_image.dart';
import 'package:visite_musee/presentation/widgets/organismes/Responses_list.dart';

class PageAccueil extends StatefulWidget {
  const PageAccueil({
    required this.musee,
    super.key,
  });

  final Musee musee;

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  bool boutonScanClignote = false;

  String? _selectedSuspectId;

  Set<String> _eliminatedSuspectsIds = {};

  // NOUVEAU : La bonne réponse (à définir selon l'énigme)
  final String _correctSuspectId = 'orangutan';

  final List<Map<String, dynamic>> suspectsData = [
    {
      'id': 'chimpanzee',
      'name': 'Le Chimpanzé',
      // Assurez-vous d'avoir une image nommée 'chimpanzee.png' dans votre dossier d'assets
      'imagePath': 'assets/data/images/1a6b5d0dea10a56c25c48ee03e8fb592.png',
      'borderColor': Colors.red,
    },
    {
      'id': 'orangutan',
      'name': "L'Orang-Outan",
      // Assurez-vous d'avoir une image nommée 'orangutan.png' dans votre dossier d'assets
      'imagePath': 'assets/data/images/0b992a24c22a642789d307bc7c3ca705.png',
      // Utilisation d'un bleu distinctif
      'borderColor': Colors.blue,
    },
    {
      'id': 'lemur',
      'name': 'Le Lémurien',
      // Assurez-vous d'avoir une image nommée 'lemur.png' dans votre dossier d'assets
      'imagePath': 'assets/data/images/1b78c84a09553a045d21a21cd364d068.png',
      // Utilisation d'un vert lime ou jaune vif
      'borderColor': Colors.limeAccent,
    },
    {
      'id': 'shark',
      'name': 'Le Requin',
      // Assurez-vous d'avoir une image nommée 'shark.png' dans votre dossier d'assets
      'imagePath': 'assets/data/images/1bc110119cd0189c60e703a5a677f94e.png',
      // Utilisation d'un turquoise ou cyan
      'borderColor': Colors.green,
    },
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
        backgroundColor: AppCouleurs.noir,
        endDrawer: const MenuLateral(),
        body: SafeArea(
          child: Stack(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(
                  bottom: 2.h,
                ),
                child: SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppEspacements.espacementLateralPage,
                      ),
                      child: Column(
                        children: <Widget>[
                          BienvenueMusee(
                            musee: widget.musee,
                          ),
                          const VerticalSpace(),
                          BandeauExplicationVisiteLibre(
                            imageVisiteLibre: widget.musee.imageVisiteLibre,
                          ),
                          const VerticalSpace(),
                          ResponsesList(
                            suspectsData: suspectsData,
                            selectedSuspectId: _selectedSuspectId,
                            eliminatedSuspectsIds: _eliminatedSuspectsIds, // NOUVEAU : Passer la liste des éliminés
                            onSuspectSelected: (suspectId) {
                              setState(() {
                                // 1. Gérer la sélection/désélection normale
                                if (_selectedSuspectId == suspectId) {
                                  _selectedSuspectId = null; // Désélectionner
                                } else {
                                  _selectedSuspectId = suspectId; // Sélectionner
                                }

                                // 2. Gérer l'élimination (si la sélection est finale/confirmée)
                                // *Pour l'instant, nous allons griser tout ce qui n'est pas correct lors du clic.*

                                // Si le suspect cliqué n'est PAS le bon et n'est PAS déjà éliminé
                                if (suspectId != _correctSuspectId && !_eliminatedSuspectsIds.contains(suspectId)) {
                                  // Ajouter à la liste des éliminés
                                  _eliminatedSuspectsIds.add(suspectId);
                                  // On désélectionne également immédiatement pour ne garder que la case grisée
                                  _selectedSuspectId = null;
                                }

                                // OPTIONNEL : Si c'est la bonne réponse, on peut la laisser sélectionnée et gérer le succès
                                // else if (suspectId == _correctSuspectId) {
                                //    // Logique de succès : navigation, validation, etc.
                                // }
                              });
                            },
                          ),
                            const VerticalSpace(),
                          GrilleParcours(
                            parcours: widget.musee.contenuFr.parcours,
                            parcoursMoment:
                                widget.musee.contenuFr.parcoursMoment,
                            musee: widget.musee,
                            parcoursScenarises: widget
                                .musee.contenuScenarise?.parcoursScenarises,
                          ),
                          SizedBox(
                            height: MenuBas.height,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const MenuBas(
                indexOngletActif: OngletsApp.accueil,
              ),
            ],
          ),
        ),
      );
}
