import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/response.dart';
import 'package:visite_musee/presentation/widgets/atomes/quiz_case.dart';

import '../../styles/couleurs.dart';
import '../../styles/polices.dart';

/**
 * @brief Grille contenant les différents choix du quiz sous forme de cases
 * @param reponses Liste des réponses du quiz
 * @return Widget contenant la grille des réponses
 */
class QuizGrille extends StatefulWidget {
  final List<Reponse> reponses;

  const QuizGrille({
    required this.reponses,
    super.key,
  });

  @override
  State<QuizGrille> createState() => _QuizGrilleState();
}

class _QuizGrilleState extends State<QuizGrille> {
  int? selectedIndex;
  int? bonneReponseIndex;
  /* Liste des indices des réponses qui sont incorrectes */
  List<int> indicesDesErreurs = [];
  bool quizReussi = false;
  int nbTentatives = 0;

  /* icon permettant de différencier facilement les réponses*/
  static const List<Icon> _choixIcones = [
    Icon(Icons.square_outlined, color: Colors.white),
    Icon(Icons.circle_outlined, color: Colors.white),
    Icon(Icons.star_border, color: Colors.white),
    Icon(Icons.change_history, color: Colors.white)
  ];

  /*fonction permettant de sélectionner une réponse*/
  void _selectReponse(int index) {
    if (indicesDesErreurs.contains(index) || quizReussi || nbTentatives > 2)
      return;

    setState(() {
      selectedIndex = index;
    });
  }

  /* Fonction verifiant si la réponse est bonne ou pas */
  void verifierReponse() {
    /* On ferme la pop up si le quiz a été terminé */
    if (quizReussi || nbTentatives >= 2) {
      Navigator.of(context).pop(quizReussi);
      return;
    }

    if (selectedIndex == null) return;
    /* on gère le cas ou le user se trompe trop*/
    nbTentatives++;

    final reponse = widget.reponses[selectedIndex!];

    /* On informe si la réponse est bonne */
    if (reponse.estBonneReponse) {
      setState(() {
        quizReussi = true;
        bonneReponseIndex = selectedIndex;
      });
    } else {
      setState(() {
        indicesDesErreurs.add(selectedIndex!);
        selectedIndex = null;
        HapticFeedback.mediumImpact();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.only(top: 0, bottom: 2, left: 5, right: 5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...List.generate(widget.reponses.length, (index) {
                final reponse = widget.reponses[index];
                final icone = _choixIcones[index % _choixIcones.length];

                final bool estErreur = indicesDesErreurs.contains(index);
                final bool estSelectionnee = selectedIndex == index;
                final bool estBonne = bonneReponseIndex == index;
                Color couleur;

                /*Couleurs des case (selected, neutral, error, right answer) */
                if (estBonne) {
                  couleur = Colors.green; // ✅ Bonne réponse
                } else if (estErreur) {
                  couleur = AppCouleurs.menu;
                } else if (estSelectionnee) {
                  couleur = AppCouleurs.principale;
                } else {
                  couleur = AppCouleurs.gris;
                }
                /* Widget contenant une réponse */
                return QuizCase(
                  key: Key('quiz_answer_$index'),
                  titre: reponse.titre,
                  couleur: couleur,
                  icone: icone,
                  estActive: !estErreur,
                  onTap: () => _selectReponse(index),
                );
              }),
              //const SizedBox(height: 20),
              if (quizReussi)
                AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    children: const [
                      SizedBox(height: 10),
                      Text(
                        "Bravo! 🐒",
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Tu peux obtenir un indice.",
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else if (nbTentatives >= 2)
                AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        "Oh non... 🐒",
                        style: TextStyle(
                          color: Colors.red[800],
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Tu t'es trompé deux fois... Dommage...",
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              Container(
                margin: EdgeInsets.symmetric(vertical: 1.h),
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      (selectedIndex != null || quizReussi || nbTentatives >= 2)
                          ? verifierReponse
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: (quizReussi)
                        ? Colors.green
                        : nbTentatives >= 2
                            ? Colors.red[800]
                            : AppCouleurs.principale,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(45),
                    ),
                  ),
                  child: Text(
                    (quizReussi)
                        ? "Obtenir ton indice"
                        : (nbTentatives >= 2)
                            ? "Passer à la suite"
                            : "Valider",
                    style: AppPolices.petitTexte.copyWith(
                      color: AppCouleurs.blanc,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            ],
          ),
        ));
  }
}
