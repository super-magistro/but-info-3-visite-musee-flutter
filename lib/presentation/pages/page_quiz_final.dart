import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';
import 'package:visite_musee/presentation/widgets/organismes/overlay_recompense.dart';
import 'package:visite_musee/routes/app_router.dart';

import '../../domain/models/indice.dart';
import '../cubit/indice/indice_cubit.dart';
import '../cubit/indice/indice_state.dart';

class PageQuizFinal extends StatefulWidget {
  const PageQuizFinal({super.key});

  @override
  State<PageQuizFinal> createState() => _PageQuizFinalState();
}

class _PageQuizFinalState extends State<PageQuizFinal> {
  Map<String, dynamic>? _configEnigme;
  bool _isLoading = true;

  int? _indexSelectionne;
  final List<int> _indexEchecs = [];
  int nbErreurs = 0;
  bool isAlerteActive = false;
  bool aGagneLocal = false;

  // --- VARIABLES POUR L'OVERLAY ET LES INDICES ---
  bool _showOverlayRecompense = false;
  String _currentIndicePath =
      'assets/parcours_scenarises/calque_assets/zarafa_introduction_enigme.png';

  // NOUVEAU : Liste pour stocker les indices gagnés pendant CE quiz
  final List<Indice> _indicesDecouvertsLocalement = [];

  @override
  void initState() {
    super.initState();
    _loadEnigmeData();
  }

  Future<void> _loadEnigmeData() async {
    try {
      final state = context.read<ParcoursCubit>().state;
      if (state is ParcoursEnCoursState) {
        final String? idParcours = state.parcours.idUnique.toString();
        final String response = await DefaultAssetBundle.of(context).loadString(
            'assets/data/parcours-scenarises/parcours_dialogues.json');
        final data = await json.decode(response);
        final String enigmeKey = "enigme_finale_parcours_$idParcours";

        setState(() {
          _configEnigme = data[enigmeKey] ?? data['enigme_finale'];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Erreur chargement JSON Quiz: $e");
      setState(() => _isLoading = false);
    }
  }

  void _validerReponse() {
    if (_indexSelectionne == null || _configEnigme == null) return;

    final selectedSuspectId =
        _configEnigme!['suspects'][_indexSelectionne!]['id'];
    final correctId = _configEnigme!['correctSuspectId'];

    if (selectedSuspectId == correctId) {
      // --- VICTOIRE ---
      setState(() {
        aGagneLocal = true;
        isAlerteActive = true;
      });
    } else {
      // --- ERREUR ---
      setState(() {
        nbErreurs++;
        _indexEchecs.add(_indexSelectionne!);
        _indexSelectionne = null;

        if (nbErreurs >= (_configEnigme!['maxErrors'] ?? 3)) {
          // ÉCHEC FINAL (Ex: 3ème erreur)
          aGagneLocal = false;
          isAlerteActive = true;
        } else {
          // AFFICHER L'INDICE CADEAU (1ère ou 2ème erreur)
          final indicesList = _configEnigme!['indices'] as List?;

          if (indicesList != null && indicesList.length >= nbErreurs) {
            final indiceData = indicesList[
                nbErreurs - 1]; // Récupère l'indice correspondant à l'erreur

            _currentIndicePath = indiceData['image'] ??
                indiceData['value'] ??
                _currentIndicePath;
            _showOverlayRecompense = true; // Déclenche l'animation du cadeau

            // --- AJOUT DE L'INDICE DANS NOTRE LISTE LOCALE ---
            final nouvelIndice = Indice(
              id: "indice_final_$nbErreurs",
              type: IndiceType.image, // Adapte si c'est du texte
              value: _currentIndicePath,
            );

            // On vérifie qu'on ne l'a pas déjà ajouté, puis on l'ajoute
            if (!_indicesDecouvertsLocalement
                .any((i) => i.id == nouvelIndice.id)) {
              _indicesDecouvertsLocalement.add(nouvelIndice);
            }
          }
        }
      });
    }
  }

  void _quitterQuiz() async {
    if (!isAlerteActive) return;

    setState(() => isAlerteActive = false);

    // Petite pause pour laisser le calque disparaître en douceur
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      final state = context.read<ParcoursCubit>().state;

      if (state is ParcoursEnCoursState) {
        // Redirection vers la page de conversation de fin de parcours
        Navigator.pushReplacementNamed(
          context,
          '/page_fin_parcours_conversation',
          arguments: PageFinParcoursConversationArguments(
            parcours: state.parcours,
            aGagne: aGagneLocal,
            parcoursSuggere: null,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, state) {
        if (state is! ParcoursEnCoursState || _isLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFF1E1E1E),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final parcours = state.parcours;
        final suspects = _configEnigme!['suspects'] as List;

        return Calque(
          alerteActive: isAlerteActive,
          nomImage:
              aGagneLocal ? 'zarafa_outro_win.png' : 'zarafa_outro_lose.png',
          texteAlerte: aGagneLocal
              ? 'Bravo !\nEnquête résolue !'
              : 'Oh non !\nTu as échoué...',
          onTap: _quitterQuiz,
          // --- INTÉGRATION DE L'OVERLAY ICI ---
          body: OverlayRecompense(
            estVisible: _showOverlayRecompense,
            cheminIndice: _currentIndicePath,
            // NOUVEAU : On ajoute le texte spécifique
            messagePersonnalise: "Mauvaise réponse...\nRetente ta chance !",
            onFermer: () => setState(() => _showOverlayRecompense = false),
            child: Scaffold(
              backgroundColor: const Color(0xFF1E1E1E),
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header (Bouton Retour + Titre)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                              child: Text(parcours.titre,
                                  style: AppPolices.titre1)),
                        ],
                      ),
                    ),

                    // 2. Zone Question (Zarafa + Bulle) - Rendue un peu plus compacte
                    _buildZoneQuestion(_configEnigme!['introMessages']?.first ??
                        "Qui est le coupable ?"),

                    // 3. Texte Tentatives
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding:
                            const EdgeInsets.only(right: 20, bottom: 5, top: 5),
                        child: Text(
                            "Tentative ${nbErreurs + 1}/${_configEnigme!['maxErrors'] ?? 3}",
                            style: AppPolices.paragrapheTexte),
                      ),
                    ),

                    // 4. Grille des images Dynamique (Zéro Scroll)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        // NOUVEAU: LayoutBuilder pour calculer l'espace exact disponible
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            // On déduit l'espace entre les éléments
                            const double crossAxisSpacing = 15;
                            const double mainAxisSpacing = 14;

                            // Calcul de la taille d'une cellule pour remplir l'espace
                            final double availableWidth = constraints.maxWidth;
                            final double availableHeight =
                                constraints.maxHeight;

                            final double cellWidth =
                                (availableWidth - crossAxisSpacing) / 2;
                            final double cellHeight =
                                (availableHeight - mainAxisSpacing) / 2;

                            // Calcul du ratio pour que la grille remplisse parfaitement la zone
                            // Évite la division par zéro avec une sécurité
                            final double dynamicAspectRatio =
                                cellHeight > 0 ? (cellWidth / cellHeight) : 1.0;

                            return GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              // Scroll désactivé
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: crossAxisSpacing,
                                mainAxisSpacing: mainAxisSpacing,
                                childAspectRatio:
                                    dynamicAspectRatio, // Ratio magique calculé
                              ),
                              itemCount: suspects.length,
                              itemBuilder: (context, index) {
                                final suspect = suspects[index];
                                return _buildCarteOption(
                                  suspect['imagePath'],
                                  index,
                                  _indexSelectionne == index,
                                  _indexEchecs.contains(index),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),

                    // 5. Boutons du bas (rendus très légèrement plus compacts)
                    _buildBarreAction(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildZoneQuestion(String question) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Zarafa (réduite de 200 à 120 pour laisser plus de place aux images)
          SizedBox(
            width: 120,
            child: Padding(
              padding: const EdgeInsets.only(top: 10), // Padding réduit
              child: ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: 0.7, // Ajusté pour bien voir Zarafa
                  child: Image.asset(
                    'assets/parcours_scenarises/calque_assets/zarafa_introduction_enigme.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Bulle de texte
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 10), // Margin réduit
              padding: const EdgeInsets.all(12), // Padding réduit
              decoration: BoxDecoration(
                color: const Color(0xFF333333),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.search,
                          color: AppCouleurs.principale,
                          size: AppPolices.petitTexte.fontSize),
                      const SizedBox(width: 5),
                      Text("À toi de jouer !",
                          style: AppPolices.petitTexte
                              .copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(question, style: AppPolices.paragrapheTexte),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarteOption(
      String path, int index, bool estSelectionne, bool estEnEchec) {
    return GestureDetector(
      onTap:
          estEnEchec ? null : () => setState(() => _indexSelectionne = index),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2C),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: estSelectionne
                    ? AppCouleurs.principale
                    : Colors.transparent,
                width: 20,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.asset(path, fit: BoxFit.cover),
            ),
          ),
          // Overlay assombri + Croix si erreur
          if (estEnEchec)
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Image.asset('assets/icons/icon_close.png',
                    width: 60, height: 60, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBarreAction() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 15),
      // Marge du bas réduite
      child: Column(
        children: [
          // Bouton Vérifier
          SizedBox(
            width: double.infinity,
            height: 50, // Réduit de 55 à 50
            child: ElevatedButton(
              onPressed: _indexSelectionne != null ? _validerReponse : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppCouleurs.principale,
                disabledBackgroundColor: const Color(0xFF4A4A4A),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: Text(
                  _indexSelectionne != null
                      ? "Vérifier ma réponse !"
                      : "Sélectionne une réponse !",
                  style: AppPolices.paragrapheTexteEnGras),
            ),
          ),
          const SizedBox(height: 10), // Réduit de 15 à 10
          // Bouton Indices
          SizedBox(
            width: double.infinity,
            height: 50, // Réduit de 55 à 50
            child: ElevatedButton.icon(
              onPressed: _afficherPopupIndices,
              icon: Icon(Icons.search,
                  color: AppCouleurs.principale,
                  size: AppPolices.paragrapheTexteEnGras.fontSize),
              label: Text("Besoin d'aide ? Consulte tes indices !",
                  style: AppPolices.paragrapheTexteEnGras),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A4A4A),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- POPUP DES INDICES DEBLOQUES (AVEC BLOCBUILDER POUR METTRE A JOUR EN TEMPS REEL) ---
  void _afficherPopupIndices() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8), // Fond semi-transparent
      builder: (BuildContext context) {
        return BlocBuilder<IndiceCubit, IndiceState>(
          builder: (context, state) {
            // 1. On récupère les indices trouvés tout au long du parcours via le Cubit
            final List<Indice> indicesDevines = state.listeIndices.entries
                .where((entry) => entry.value == true)
                .map((entry) => entry.key)
                .toList();

            // 2. NOUVEAU : On y ajoute les indices découverts localement pendant ce quiz !
            indicesDevines.addAll(_indicesDecouvertsLocalement);

            return Dialog(
              backgroundColor: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 1.5)),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Voici les indices que tu as pu débloquer au cours du parcours :",
                      textAlign: TextAlign.center,
                      style: AppPolices.paragrapheTexteEnGras,
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5),
                      child: indicesDevines.isEmpty
                          ? Text("Aucun indice trouvé pour le moment.",
                              style: AppPolices.petitTexteMisEnAvant)
                          : ListView.separated(
                              shrinkWrap: true,
                              itemCount: indicesDevines.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 15),
                              itemBuilder: (context, index) {
                                final item = indicesDevines[index];
                                return _buildElementIndicePopup(item);
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildElementIndicePopup(dynamic indice) {
    final bool isImage = indice.type == IndiceType.image;

    return Container(
      width: double.infinity,
      padding: isImage ? EdgeInsets.zero : const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isImage ? Colors.transparent : const Color(0xFF4A002A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppCouleurs.principale, width: 2),
      ),
      child: isImage
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(indice.value, fit: BoxFit.cover),
            )
          : Text(indice.value, style: AppPolices.paragrapheTexte),
    );
  }
}
