import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/gallerie_image_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

/// ### Elément de conversation contenant une galerie d'images.
class ConversationElementGallerie extends ElementDeConversation {
  const ConversationElementGallerie(
    this.images, {
    super.estUnELementBloquant,
    super.temporisation,
  });

  final List<String> images;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      GallerieImageMessage(
        images: images,
      );
}
