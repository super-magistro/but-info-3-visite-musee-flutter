import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

abstract class ElementDeConversation {
  const ElementDeConversation({
    this.avatar,
    this.estUnELementBloquant = false,
    this.temporisation = temporisationDefaut,
    this.peutPorterUnAvatar = true,
  });

  final bool estUnELementBloquant;
  final int temporisation;
  final bool peutPorterUnAvatar;
  final String? avatar;

  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  });
}
