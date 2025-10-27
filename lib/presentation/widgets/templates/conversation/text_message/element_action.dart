
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/action.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementAction extends ElementDeConversation {
  const ConversationElementAction({
    required this.action, super.estUnELementBloquant,
    super.temporisation = 0,
    super.peutPorterUnAvatar = false,
  });

  final void Function() action;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) => // Ne sera pas build
      Action(action: action);
}
