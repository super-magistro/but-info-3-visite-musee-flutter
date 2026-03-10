import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';
import 'package:visite_musee/presentation/widgets/organismes/overlay_recompense.dart';
import 'package:visite_musee/routes/app_router.dart';

import '../../domain/models/indice.dart';
import '../../main.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEnigmeData();
    });
  }

  Future<void> _loadEnigmeData() async {
    try {
      final state = context.read<ParcoursCubit>().state;
      if (state is ParcoursEnCoursState) {
        final String idParcours = state.parcours.idUnique.toString();

        String jsonString = "";

        // 1. On cherche d'abord le fichier téléchargé (publication.json) en local
        try {
          final directory = await getApplicationDocumentsDirectory();
          final file = File('${directory.path}/publication.json');

          if (await file.exists()) {
            jsonString = await file.readAsString();
          }
        } catch (e) {
          debugPrint("⚠️ Impossible de lire le fichier local : $e");
        }

        // 2. Si le fichier local n'existe pas ou est vide, on prend l'asset natif
        if (jsonString.isEmpty) {
          final slug = dotenv.env["SLUG_MUSEE"] ?? "default";
          jsonString = await rootBundle.loadString('assets/data/$slug.json');
        }

        // 3. On décode le JSON en Map
        final data = json.decode(jsonString);

        Map<String, dynamic>? enigmeTrouvee;

        // 🚨 FIX : On suit l'arborescence exacte de ton JSON : contenu -> Fr -> parcours / parcoursScenarise
        final contenuFr = data['contenu']?['Fr'];

        if (contenuFr != null) {
          // A. On cherche d'abord dans les parcours classiques
          final listParcours = contenuFr['parcours'] as List<dynamic>? ?? [];
          for (var p in listParcours) {
            if (p['id'].toString() == idParcours || p['idUnique'].toString() == idParcours) {
              enigmeTrouvee = p['questions']?['enigme_finale'];
              break;
            }
          }

          // B. Si on ne l'a pas trouvé, on cherche dans les parcours scénarisés
          if (enigmeTrouvee == null) {
            // Note : dans ton JSON c'est "parcoursScenarise" (sans S à la fin)
            final listScenarises = contenuFr['parcoursScenarise'] as List<dynamic>? ?? [];
            for (var p in listScenarises) {
              if (p['id'].toString() == idParcours || p['idUnique'].toString() == idParcours) {
                enigmeTrouvee = p['questions']?['enigme_finale'];
                break;
              }
            }
          }
        }

        setState(() {
          _configEnigme = enigmeTrouvee;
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


    final bool resultatFinal = aGagneLocal;

    setState(() => isAlerteActive = false);

    // Petite pause pour laisser le calque disparaître en douceur
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      final state = context.read<ParcoursCubit>().state;

      if (state is ParcoursEnCoursState) {

        if (resultatFinal) {
          Navigator.pushReplacementNamed(
            context,
            '/page_fin_parcours_conversation',
            arguments: PageFinParcoursConversationArguments(
              parcours: state.parcours,
              // On envoie le vrai résultat du quiz
              aGagne: true,
              // On peut retrouver le parcours suggéré en demandant au repository
              parcoursSuggere: null, // On s'en occupe juste en dessous
            ),
          );
        }else{
          Navigator.pushReplacementNamed(
            context,
            '/page_fin_parcours_conversation',
            arguments: PageFinParcoursConversationArguments(
              parcours: state.parcours,
              // On envoie le vrai résultat du quiz
              aGagne: false,
              // On peut retrouver le parcours suggéré en demandant au repository
              parcoursSuggere: null, // On s'en occupe juste en dessous
            ),
          );
        }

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

        // 🚨 SÉCURITÉ ANTI-CRASH SI L'ÉNIGME EST INTROUVABLE
        if (_configEnigme == null) {
          return Scaffold(
            backgroundColor: const Color(0xFF1E1E1E),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Impossible de charger l'énigme de fin.",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(backgroundColor: AppCouleurs.principale),
                    child: const Text("Retour", style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            ),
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
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Text(parcours.titre, style: AppPolices.titre1),
                        ],
                      ),
                    ),

                    // 2. Zone Question (Zarafa + Bulle)
                    _buildZoneQuestion(_configEnigme!['introMessages']?.first ??
                        "Qui est le coupable ?"),

                    // 3. Texte Tentatives
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 20, bottom: 10),
                        child: Text(
                          "Tentative ${nbErreurs + 1}/${_configEnigme!['maxErrors'] ?? 3}",
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                    // 4. Grille des images
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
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
          SizedBox(
            width: 200,
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: 0.6,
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
                      Icon(Icons.search,
                          color: AppCouleurs.principale,
                          size: AppPolices.petitTexte.fontSize),
                      const SizedBox(width: 5),
                      Text("À toi de jouer !",
                          style: AppPolices.petitTexte
                              .copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 10),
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
              child: Image.asset(path,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity),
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
                    width: 120, height: 120, color: Colors.white),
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
          const SizedBox(height: 15),
          // Bouton Indices
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              onPressed: _afficherPopupIndices,
              icon: Icon(Icons.search, color: AppCouleurs.principale),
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
                    const Text(
                      "Voici les indices que tu as pu débloquer au cours du parcours :",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5),
                      child: indicesDevines.isEmpty
                          ? const Text("Aucun indice trouvé pour le moment.",
                          style: TextStyle(color: Colors.grey))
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

    // 🚨 FIX : On reconstruit le bon chemin de l'image pour éviter l'erreur "Asset not found"
    String cheminIndice = indice.value;
    if (isImage && cheminIndice.isNotEmpty) {
      if (!cheminIndice.startsWith('assets/') && !cheminIndice.startsWith('images/')) {
        cheminIndice = 'assets/data/images/$cheminIndice';
      } else if (cheminIndice.startsWith('images/')) {
        cheminIndice = 'assets/data/$cheminIndice';
      }
    }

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
        child: Image.asset(cheminIndice, fit: BoxFit.cover), // Utilisation du chemin corrigé
      )
          : Text(
        indice.value,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        textAlign: TextAlign.center,
      ),
    );
  }
}