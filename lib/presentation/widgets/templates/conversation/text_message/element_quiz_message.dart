import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/domain/models/quizz.dart'; // Import de votre classe Quiz
import 'package:visite_musee/domain/models/response.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/presentation/widgets/organismes/QuizMessageWidget.dart';




class ConversationElementQuiz extends ElementDeConversation {
  final Quiz quiz;
  final Function(Reponse) onAction;

  const ConversationElementQuiz({
    required this.quiz,
    required this.onAction,
    super.estUnELementBloquant = true,
    super.temporisation = 500,
  });

  @override
  ElementDeConversationWidget getWidget({
    ConversationTheme theme = ConversationTheme.SOMBRE,
  }) => QuizMessageWidget(
    reponses: quiz.reponses,
    onSelection: onAction,
    theme: theme,
  );
}