import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';

class PageQuizFinal extends StatefulWidget {
  const PageQuizFinal({super.key});

  @override
  State<PageQuizFinal> createState() => _PageQuizFinalState();
}

class _PageQuizFinalState extends State<PageQuizFinal> {
  int? _indexSelectionne;
  final List<int> _indexEchecs = [];

  // États pour la gestion des tentatives et du Calque
  int nbErreurs = 0;
  bool isAlerteActive = false;
  bool aGagneLocal = false;

  final List<String> _optionsImages = [
    'assets/images/quiz/option_1.png',
    'assets/images/quiz/option_2.png',
    'assets/images/quiz/option_3.png',
    'assets/images/quiz/option_4.png',
  ];

  final int _indexCorrect = 2;

  void _validerReponse() {
    if (_indexSelectionne == null) return;

    if (_indexSelectionne == _indexCorrect) {
      // VICTOIRE : On affiche le calque immédiatement
      setState(() {
        aGagneLocal = true;
        isAlerteActive = true;
      });
    } else {
      // ERREUR
      setState(() {
        nbErreurs++;
        _indexEchecs.add(_indexSelectionne!);
        _indexSelectionne = null; // Reset de la sélection

        // On ne déclenche le calque de défaite qu'au bout de 3 erreurs
        if (nbErreurs >= 3) {
          aGagneLocal = false;
          isAlerteActive = true;
        } else {
          // Petit feedback visuel rapide sans bloquer l'écran
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Raté ! Il te reste ${3 - nbErreurs} tentative(s)"),
              duration: const Duration(seconds: 1),
              backgroundColor: Colors.orange,
            ),
          );
        }
      });
    }
  }

  void _quitterQuiz() async {
    setState(() => isAlerteActive = false);
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      Navigator.pop(context, aGagneLocal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String imageZarafa = aGagneLocal
        ? 'zarafa_outro_win.png'
        : 'zarafa_outro_lose.png';

    final String texteZarafa = aGagneLocal
        ? 'Bravo !\nEnquête résolue avec succès !'
        : 'Oh non !\nTu as épuisé toutes tes chances...';

    return Calque(
      alerteActive: isAlerteActive,
      nomImage: imageZarafa,
      texteAlerte: texteZarafa,
      onTap: _quitterQuiz, // Quitte dans les deux cas (victoire ou 3 erreurs)
      body: Scaffold(
        backgroundColor: AppCouleurs.noir,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(AppEspacements.normal),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BoutonRetour(onTap: () => Navigator.pop(context)),
                    // Affichage des coeurs ou du texte des tentatives
                    _buildTentativesCounter(),
                  ],
                ),
              ),
              _buildZoneQuestion(),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: _optionsImages.length,
                  itemBuilder: (context, index) {
                    final bool estSelectionne = _indexSelectionne == index;
                    final bool estEnEchec = _indexEchecs.contains(index);
                    return _buildCarteImage(index, estSelectionne, estEnEchec);
                  },
                ),
              ),
              _buildBarreAction(),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pour afficher visuellement le nombre de vies restantes
  Widget _buildTentativesCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: List.generate(3, (index) {
          return Icon(
            index < (3 - nbErreurs) ? Icons.favorite : Icons.favorite_border,
            color: AppCouleurs.principale,
            size: 20,
          );
        }),
      ),
    );
  }

  Widget _buildZoneQuestion() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Conteneur pour couper l'image de la girafe
          SizedBox(
            height: 80, // Hauteur réduite pour couper l'image
            width: 80,
            child: ClipRect( // On s'assure que rien ne dépasse du cadre
              child: OverflowBox(
                maxHeight: 150, // On laisse l'image originale être plus grande
                alignment: Alignment.topCenter, // On cale le haut (la tête) en haut du cadre
                child: Image.asset(
                  'assets/parcours_scenarises/calque_assets/zarafa_introduction_enigme.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF2C2C2C),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                "Alors, quel objet a été utilisé pour ouvrir la vitrine ?",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarteImage(int index, bool estSelectionne, bool estEnEchec) {
    return GestureDetector(
      onTap: estEnEchec ? null : () => setState(() => _indexSelectionne = index),
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: estSelectionne ? AppCouleurs.principale : Colors.transparent,
                width: 4,
              ),
            ),
            child: Opacity(
              opacity: estEnEchec ? 0.3 : 1.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(_optionsImages[index], fit: BoxFit.cover),
              ),
            ),
          ),
          if (estEnEchec)
            Center(
              child: Image.asset(
                'assets/icons/icon_close.png',
                width: 70, height: 70, color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBarreAction() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton(
          onPressed: _indexSelectionne != null ? _validerReponse : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppCouleurs.principale,
            disabledBackgroundColor: Colors.white10,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          child: Text(
            _indexSelectionne != null ? "VÉRIFIER LA RÉPONSE" : "CHOISIS UNE IMAGE",
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}