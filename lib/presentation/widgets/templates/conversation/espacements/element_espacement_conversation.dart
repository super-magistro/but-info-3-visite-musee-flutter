import 'package:visite_musee/presentation/widgets/templates/conversation/espacements/espacement_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ElementEspacementConversation extends ElementDeConversation {
  const ElementEspacementConversation({
    required this.hauteur,
  }) : super(
          estUnELementBloquant: false,
          temporisation: 0,
        );

  final double hauteur;

  @override
  bool get peutPorterUnAvatar => false;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      EspacementConversation(taille: hauteur);
}
