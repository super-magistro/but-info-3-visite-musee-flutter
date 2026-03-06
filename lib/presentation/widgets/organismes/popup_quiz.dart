import 'package:flutter/material.dart';

import '../../../domain/models/response.dart';
import '../../styles/couleurs.dart';
import '../atomes/question_quiz.dart';
import '../atomes/titre.dart';
import '../molecules/quiz_grille.dart';

class PopupQuiz extends StatelessWidget {
  final String titre;
  final String question;
  final List<Reponse> reponses;

  const PopupQuiz({
    required this.titre,
    required this.question,
    required this.reponses,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      backgroundColor: AppCouleurs.actuCarrousel,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      /* on limite la hauteur de la pop up à 80% de l'écran */
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.8,
          /* pour la largeur sur tablette */
          maxWidth: 500,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              /* header non scrollable */
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  /*sprite the zarafa en mini */
                  SizedBox(
                    width: 80,
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: 0.5,
                        child: Image.asset(
                          'assets/parcours_scenarises/calque_assets/zarafa_introduction_enigme.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  /* Titre et son icon*/
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome,
                                color: AppCouleurs.principale),
                            SizedBox(width: 8),
                          ],
                        ),
                        Titre(contenu: titre),
                      ],
                    ),
                  ),
                ],
              ),

              /* contenu potentiellement scrollable */
              Expanded(
                  child: SingleChildScrollView(
                      child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  /// ❓ Question
                  QuestionQuiz(
                    question: question,
                  ),

                  const SizedBox(height: 8),

                  /// 🎯 Grille réponses
                  QuizGrille(
                    reponses: reponses,
                  ),
                ],
              )))
            ],
          ),
        ),
      ),
    );
  }
}
