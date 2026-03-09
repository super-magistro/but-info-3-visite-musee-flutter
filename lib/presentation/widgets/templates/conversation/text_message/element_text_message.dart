import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementTexteMessage extends ElementDeConversation {
  const ConversationElementTexteMessage(
    this.texte, {
    super.estUnELementBloquant,
    super.temporisation,
    super.avatar,
    super.peutPorterUnAvatar = true,
  });

  final String texte;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      TextMessage(
        message: texte,
        theme: theme,
        estUnELementBloquant: estUnELementBloquant,
      );
}
