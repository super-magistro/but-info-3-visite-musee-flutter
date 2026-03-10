import 'package:visite_musee/domain/models/quizz.dart'; // Import de votre classe Quiz
import 'package:visite_musee/domain/models/response.dart';
import 'package:visite_musee/presentation/widgets/organismes/quiz_message_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementQuiz extends ElementDeConversation {
  final Quiz quiz;
  final Function(Reponse, int)
      onAction; // Ajout de l'index pour savoir quel bouton griser
  final List<int> indicesErreurs; // Liste des index à griser

  const ConversationElementQuiz({
    required this.quiz,
    required this.onAction,
    this.indicesErreurs = const [], // Par défaut, aucune erreur
    super.estUnELementBloquant = true,
    super.temporisation = 500,
  });

  @override
  ElementDeConversationWidget getWidget({
    ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      QuizMessageWidget(
        reponses: quiz.reponses,
        indicesErreurs: indicesErreurs, // On transmet les erreurs au Widget UI
        onSelection: (reponse, index) => onAction(reponse, index),
        theme: theme,
      );
}
