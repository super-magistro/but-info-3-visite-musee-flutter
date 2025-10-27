import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/image_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementImageMessage extends ElementDeConversation {
  const ConversationElementImageMessage(
    String this.image, {
    this.auteur,
    this.legende,
    this.imageDeBase,
    super.estUnELementBloquant,
    super.temporisation,
  });

  final String image;
  final String? auteur;
  final String? legende;
  final String? imageDeBase;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      ImageMessage(
        image: image,
        imageFocus: imageDeBase,
        auteur: auteur,
        legende: legende,
      );
}
