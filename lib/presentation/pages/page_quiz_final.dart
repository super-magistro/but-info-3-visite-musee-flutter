import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';

class PageQuizFinal extends StatefulWidget {
  const PageQuizFinal({super.key});

  @override
  State<PageQuizFinal> createState() => _PageQuizFinalState();
}

class _PageQuizFinalState extends State<PageQuizFinal> {
  int? _indexSelectionne;

  // Données fictives - À remplacer par tes données réelles (modèle Parcours)
  final List<String> _optionsImages = [
    'assets/images/quiz/option_1.png',
    'assets/images/quiz/option_2.png',
    'assets/images/quiz/option_3.png',
    'assets/images/quiz/option_4.png',
  ];

  void _validerReponse() {
    if (_indexSelectionne == null) return;

    // Logique de vérification
    final bool estCorrect = _indexSelectionne == 2; // Exemple : la 3ème image est la bonne

    // Retourne le résultat à la page précédente ou navigue vers la suite
    Navigator.pop(context, estCorrect);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.noir,
      body: Stack(
        children: [
          // 1. Fond avec un léger dégradé pour la profondeur
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppCouleurs.noir,
                    AppCouleurs.noir.withOpacity(0.8),
                    const Color(0xFF1A1A1A),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 2. Header avec Bouton Retour
                Padding(
                  padding: EdgeInsets.all(AppEspacements.normal),
                  child: BoutonRetour(onTap: () => Navigator.pop(context)),
                ),

                // 3. Zone de la Question (Zarafa + Bulle)
                _buildZoneQuestion(),

                const SizedBox(height: 20),

                // 4. Grille de sélection d'images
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
                      return _buildCarteImage(index, estSelectionne);
                    },
                  ),
                ),

                // 5. Barre d'action basse
                _buildBarreAction(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoneQuestion() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar Zarafa
          Container(
            height: 120,
            width: 100,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/zarafa_detective.png'),
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Bulle de texte
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20, left: 10),
              decoration: const BoxDecoration(
                color: Color(0xFF2C2C2C),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: const Text(
                "Alors, d'après tes indices, quel objet a été utilisé pour ouvrir la vitrine ?",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarteImage(int index, bool estSelectionne) {
    return GestureDetector(
      onTap: () => setState(() => _indexSelectionne = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: estSelectionne ? AppCouleurs.principale : Colors.transparent,
            width: 4,
          ),
          boxShadow: estSelectionne
              ? [BoxShadow(color: AppCouleurs.principale, blurRadius: 10)]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            _optionsImages[index],
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildBarreAction() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppCouleurs.noir,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: _indexSelectionne != null ? _validerReponse : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppCouleurs.principale,
                disabledBackgroundColor: Colors.white10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 0,
              ),
              child: Text(
                _indexSelectionne != null ? "VÉRFIER LA RÉPONSE" : "SÉLECTIONNE UNE IMAGE",
                style: TextStyle(
                  color: _indexSelectionne != null ? Colors.white : Colors.white24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            "Indice : Regarde bien la forme de la serrure !",
            style: TextStyle(color: Colors.white38, fontSize: 13, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}