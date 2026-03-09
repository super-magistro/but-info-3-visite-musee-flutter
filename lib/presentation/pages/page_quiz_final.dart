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

class PageQuizFinal extends StatefulWidget {
  const PageQuizFinal({super.key});

  @override
  State<PageQuizFinal> createState() => _PageQuizFinalState();
}

class _PageQuizFinalState extends State<PageQuizFinal> {
  // Données de l'énigme chargées depuis le JSON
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

  // Charge le JSON exactement comme dans FinParcoursConversation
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

    // Récupération de l'ID du suspect sélectionné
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

    // On attend un tout petit peu pour laisser l'animation du calque se finir
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      // Option A : Remplacer la page actuelle (recommandé pour une fin de parcours)
      // Cela empêche l'utilisateur de revenir au quiz avec le bouton retour.
      Navigator.pushReplacementNamed(
        context,
        '/page_fin_parcours_conversation', // Mets ici le nom de ta route cible
        arguments: PageFinParcoursConversationArguments(
          parcours: context.read<ParcoursCubit>().state.parcours!,
          aGagne: aGagneLocal,
          // Ajoute ici les autres arguments nécessaires (parcoursSuggere, etc.)
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, state) {
        if (state is! ParcoursEnCoursState || _isLoading) {
          return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator()));
        }

        final parcours = state.parcours;
        final suspects = _configEnigme!['suspects'] as List;

        return Calque(
          alerteActive: isAlerteActive,
          nomImage: aGagneLocal ? 'zarafa_outro_win.png' : 'zarafa_outro_lose.png',
          texteAlerte: aGagneLocal ? 'Bravo !\nEnquête résolue !' : 'Oh non !\nTu as échoué...',
          onTap: _quitterQuiz,
          body: PageDeBase(
            sansMarge: true,
            sansMenu: true,
            children: <Widget>[
              ImageParcoursDetaillee(
                nomParcours: parcours.titre,
                image: parcours.imageParcours,
                nombreOeuvre: parcours.listeOeuvres.length,
                duree: parcours.dureeParcours,
              ),
              Padding(
                padding: EdgeInsets.only(top: AppEspacements.petit, left: AppEspacements.normal),
                child: BoutonRetour(onTap: () => Navigator.pop(context)),
              ),
              Positioned(
                bottom: 0,
                child: Column(
                  children: [
                    TitreDetailParcours(
                      titre: parcours.titre,
                      nbOeuvre: parcours.listeOeuvres.length,
                    ),
                    Container(
                      height: MediaQuery.of(context).size.height * 0.66,
                      width: MediaQuery.of(context).size.width,
                      decoration: const BoxDecoration(
                        color: AppCouleurs.noir,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildHeaderQuiz(_configEnigme!['introMessages']?.first ?? "Qui est le coupable ?"),
                          Expanded(
                            child: GridView.builder(
                              padding: const EdgeInsets.all(20),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.1,
                              ),
                              itemCount: suspects.length,
                              itemBuilder: (context, index) {
                                final suspect = suspects[index];
                                return _buildCarteOption(
                                    suspect['imagePath'],
                                    index,
                                    _indexSelectionne == index,
                                    _indexEchecs.contains(index)
                                );
                              },
                            ),
                          ),
                          _buildBarreAction(),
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

  Widget _buildHeaderQuiz(String question) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          SizedBox(
            height: 70, width: 70,
            child: ClipRect(
              child: OverflowBox(
                maxHeight: 120, alignment: Alignment.topCenter,
                child: Image.asset('assets/parcours_scenarises/calque_assets/zarafa_introduction_enigme.png'),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF2C2C2C), borderRadius: BorderRadius.circular(15)),
              child: Text(question, style: const TextStyle(color: Colors.white, fontSize: 13)),
            ),
          ),
          const SizedBox(width: 10),
          _buildTentativesCounter(),
        ],
      ),
    );
  }

  Widget _buildTentativesCounter() {
    int max = _configEnigme?['maxErrors'] ?? 3;
    return Column(
      children: List.generate(max, (index) => Icon(
        index < (max - nbErreurs) ? Icons.favorite : Icons.favorite_border,
        color: AppCouleurs.principale, size: 18,
      )),
    );
  }

  Widget _buildCarteOption(String path, int index, bool estSelectionne, bool estEnEchec) {
    return GestureDetector(
      onTap: estEnEchec ? null : () => setState(() => _indexSelectionne = index),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: estSelectionne ? AppCouleurs.principale : Colors.transparent, width: 4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Opacity(
                opacity: estEnEchec ? 0.3 : 1.0,
                child: Image.asset(path, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
              ),
            ),
          ),
          if (estEnEchec)
            Center(child: Image.asset('assets/icons/icon_close.png', width: 60, height: 60, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildBarreAction() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
      child: SizedBox(
        width: double.infinity, height: 55,
        child: ElevatedButton(
          onPressed: _indexSelectionne != null ? _validerReponse : null,
          style: ElevatedButton.styleFrom(backgroundColor: AppCouleurs.principale, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
          child: const Text("VÉRIFIER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}