import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/response.dart'; // Import de votre classe Reponse
import 'package:visite_musee/presentation/widgets/atomes/titre.dart';
// Importez vos composants Case et Grille créés précédemment
import 'package:visite_musee/presentation/widgets/molecules/quiz_grille.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../atomes/question_quiz.dart';

class QuizMessageWidget extends ElementDeConversationWidget {
  final List<Reponse> reponses;
  final Function(Reponse, int) onSelection; // Ajout de l'int pour l'index
  final List<int> indicesErreurs; // Liste des index à griser
  final ConversationTheme theme;

  const QuizMessageWidget({
    required this.reponses,
    required this.onSelection,
    this.indicesErreurs = const [], // Par défaut vide
    this.theme = ConversationTheme.SOMBRE,
    super.key,
    super.messagePrendTouteLaLargeur = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
          width: 85.w,
          margin: EdgeInsets.only(left: 2.w, top: 1.h, bottom: 1.h),
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.circular(35),
          ),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Titre(contenu: "Quiz du parcours"),
            QuestionQuiz(
              question: "Question",
            ),
            QuizGrille(
              reponses: reponses,
            ),
          ])),
    );
  }
}
