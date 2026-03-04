import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:visite_musee/domain/models/response.dart';
import 'package:visite_musee/presentation/widgets/atomes/QuizCase.dart';

import '../../styles/couleurs.dart';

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
  List<int> indicesErreurs = [];

  /* icon permettant de différencier facilement les réponses*/
  static const List<Icon> _choixIcones = [
    Icon(Icons.square_outlined, color: Colors.white),
    Icon(Icons.circle_outlined, color: Colors.white),
    Icon(Icons.star_border, color: Colors.white),
    Icon(Icons.change_history, color: Colors.white)
  ];

  void _selectReponse(int index) {
    if (indicesErreurs.contains(index)) return;

    setState(() {
      selectedIndex = index;
    });
  }

  /* Fonction verifiant si la réponse est bonne ou pas*/
  void _valider() {
    if (selectedIndex == null) return;

    final reponse = widget.reponses[selectedIndex!];

    /* On ferme la pop up si la réponse est bonne */
    if (reponse.estBonneReponse) {
      Navigator.of(context).pop(reponse);
    } else {
      setState(() {
        indicesErreurs.add(selectedIndex!);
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
            mainAxisSize: MainAxisSize.max,
            children: [
              ...List.generate(widget.reponses.length, (index) {
                final reponse = widget.reponses[index];
                final icone = _choixIcones[index % _choixIcones.length];

                final bool estErreur = indicesErreurs.contains(index);
                final bool estSelectionnee = selectedIndex == index;
                Color couleur;

                /*Couleurs des case (selected, neutral, error) */
                if (estErreur) {
                  couleur = AppCouleurs.menu;
                } else if (estSelectionnee) {
                  couleur = Colors.pink;
                } else {
                  couleur = AppCouleurs.gris;
                }
                /* Widget contenant une réponse */
                return QuizCase(
                  titre: reponse.titre,
                  //couleur: estGrisee ? Colors.black26 : Colors.white10,
                  couleur: couleur,
                  icone: icone,
                  estActive: !estErreur,
                  onTap: () => _selectReponse(index),
                );
              }),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: selectedIndex != null ? _valider : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  "Valider",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              )
            ],
          ),
        ));
  }
}
