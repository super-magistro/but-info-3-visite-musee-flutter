import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/quizz.dart'; // Import de votre classe Quiz
import 'package:visite_musee/domain/models/response.dart'; // Import de votre classe Reponse
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

// Importez vos composants Case et Grille créés précédemment
import 'package:visite_musee/presentation/widgets/molecules/QuizGrille.dart';

class QuizMessageWidget extends ElementDeConversationWidget {
  final List<Reponse> reponses;
  final Function(Reponse) onSelection;
  final ConversationTheme theme;

  const QuizMessageWidget({
    required this.reponses,
    required this.onSelection,
    this.theme = ConversationTheme.SOMBRE,
    super.key,
    // Paramètres hérités de ElementDeConversationWidget
    super.messagePrendTouteLaLargeur = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        // Largeur de la bulle (85% de la largeur écran comme sur la maquette)
        width: 85.w,
        margin: EdgeInsets.only(
            left: 2.w,
            top: 1.h,
            bottom: 1.h
        ),
        padding: EdgeInsets.symmetric(
            horizontal: 4.w,
            vertical: 2.h
        ),
        decoration: BoxDecoration(
          // Couleur grise du cadre (D9D9D9 d'après votre capture)
          color: const Color(0xFFD9D9D9),
          borderRadius: BorderRadius.circular(35),
          border: Border.all(
            color: Colors.black.withOpacity(0.05),
            width: 1,
          ),
        ),
        child: QuizGrille(
          reponses: reponses,
          onReponseSelected: onSelection,
        ),
      ),
    );
  }
}