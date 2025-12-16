import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/image_message.dart'; // Le widget d'affichage
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementImageMessage extends ElementDeConversation {
  final String image;
  final String? auteur;
  final String? legende;
  final String? imageDeBase;

  const ConversationElementImageMessage(
      this.image, {
        this.auteur,
        this.legende,
        this.imageDeBase,
        super.estUnELementBloquant = false, // Une image n'est pas bloquante par défaut
        super.temporisation = 500,          // Petit délai pour simuler l'envoi
        super.avatar,
        super.peutPorterUnAvatar = true,    // L'IA peut porter un avatar à côté de l'image
      });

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