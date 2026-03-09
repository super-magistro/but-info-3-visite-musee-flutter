import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_parcours_detaillee.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_detail_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';
import 'package:visite_musee/routes/app_router.dart';
import 'package:visite_musee/utils/page_de_base.dart';

import '../../domain/models/indice.dart';
import '../cubit/indice/indice_cubit.dart';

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
        final String response = await DefaultAssetBundle.of(context).loadString('assets/data/parcours-scenarises/parcours_dialogues.json');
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

    final selectedSuspectId = _configEnigme!['suspects'][_indexSelectionne!]['id'];
    final correctId = _configEnigme!['correctSuspectId'];

    if (selectedSuspectId == correctId) {
      setState(() {
        aGagneLocal = true;
        isAlerteActive = true;
      });
    } else {
      setState(() {
        nbErreurs++;
        _indexEchecs.add(_indexSelectionne!);
        _indexSelectionne = null;

        if (nbErreurs >= (_configEnigme!['maxErrors'] ?? 3)) {
          aGagneLocal = false;
          isAlerteActive = true;
        }
      });
    }
  }

  void _quitterQuiz() async {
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
            parcoursSuggere: null, // Mets ici ton parcours suggéré si tu l'as passé en argument au quiz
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
          nomImage: aGagneLocal ? 'zarafa_outro_win.png' : 'zarafa_outro_lose.png',
          texteAlerte: aGagneLocal ? 'Bravo !\nEnquête résolue !' : 'Oh non !\nTu as échoué...',
          onTap: _quitterQuiz,
          body: Scaffold(
            backgroundColor: const Color(0xFF1E1E1E), // Fond gris foncé de la capture
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header (Bouton Retour + Titre)
                  // 1. Header (Bouton Retour + Titre)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                            onPressed: () {
                              // Reviens en arrière jusqu'à trouver la page de conversation existante
                              Navigator.popUntil(
                                  context,
                                  ModalRoute.withName('/page_oeuvre_conversation')
                              );
                            },
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Text(
                          parcours.titre,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  // 2. Zone Question (Zarafa + Bulle)
                  _buildZoneQuestion(_configEnigme!['introMessages']?.first ?? "Qui est le coupable ?"),

                  // 3. Texte Tentatives
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 20, bottom: 10),
                      child: Text(
                        "Tentative ${nbErreurs + 1}/${_configEnigme!['maxErrors'] ?? 3}",
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  // 4. Grille des images
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: 1.1,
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
                    ),
                  ),

                  // 5. Boutons du bas
                  _buildBarreAction(),
                ],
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
          // Image Zarafa
          Image.asset(
            'assets/parcours_scenarises/calque_assets/zarafa_introduction_enigme.png',
            height: 140, // Assez grand comme sur la maquette
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          // Bulle de texte
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF333333),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.search, color: AppCouleurs.principale, size: 14),
                      const SizedBox(width: 5),
                      const Text("À toi de jouer !", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(question, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarteOption(String path, int index, bool estSelectionne, bool estEnEchec) {
    return GestureDetector(
      onTap: estEnEchec ? null : () => setState(() => _indexSelectionne = index),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2C),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: estSelectionne ? AppCouleurs.principale : Colors.transparent,
                width: 4,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.asset(path, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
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
                child: Image.asset('assets/icons/icon_close.png', width: 60, height: 60, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBarreAction() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: Column(
        children: [
          // Bouton Vérifier
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _indexSelectionne != null ? _validerReponse : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppCouleurs.principale,
                disabledBackgroundColor: const Color(0xFF4A4A4A), // Gris foncé
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Text(
                _indexSelectionne != null ? "Vérifier ma réponse !" : "Sélectionne une réponse !",
                style: TextStyle(
                  color: _indexSelectionne != null ? Colors.white : Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          // Bouton Indices
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              onPressed: _afficherPopupIndices,
              icon: Icon(Icons.search, color: AppCouleurs.principale),
              label: const Text(
                "Besoin d'aide ? Consulte tes indices !",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A4A4A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _afficherPopupIndices() {
    // On récupère l'état entier des indices (la Map<Indice, bool>)
    final mapIndices = context.read<IndiceCubit>().state.listeIndices;

    // --- NOUVEAU : FILTRAGE DES INDICES DEVINES ---
    // On ne garde dans la liste que les "clés" (les objets Indice) dont la "valeur" (le booléen) est "true"
    final List<Indice> indicesDevines = mapIndices.entries
        .where((entry) => entry.value == true)
        .map((entry) => entry.key)
        .toList();

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8), // Fond semi-transparent
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                      child: const Icon(Icons.close, color: Colors.white, size: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Voici les indices que tu as pu débloquer au cours du parcours :",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
                  child: indicesDevines.isEmpty
                      ? const Text("Aucun indice trouvé pour le moment.", style: TextStyle(color: Colors.grey))
                      : ListView.separated(
                    shrinkWrap: true,
                    itemCount: indicesDevines.length, // On utilise la nouvelle liste filtrée
                    separatorBuilder: (_, __) => const SizedBox(height: 15),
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
  }

  Widget _buildElementIndicePopup(dynamic indice) {
    // Adaptation selon si c'est une image ou du texte
    final bool isImage = indice.type == IndiceType.image;

    return Container(
      width: double.infinity,
      padding: isImage ? EdgeInsets.zero : const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isImage ? Colors.transparent : const Color(0xFF4A002A), // Fond légèrement bordeaux pour le texte
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppCouleurs.principale, width: 2), // Bordure rose
      ),
      child: isImage
          ? ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(indice.value, fit: BoxFit.cover),
      )
          : Text(
        indice.value,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        textAlign: TextAlign.center,
      ),
    );
  }
}