import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/presentation/widgets/molecules/element_indice_image_message.dart';

class ConversationElementIndiceImageMessage extends ElementDeConversation {
  final String image;
  final String? imageDeBase;
  final String? auteur;
  final String? legende;

  const ConversationElementIndiceImageMessage(
      this.image, {
        this.imageDeBase,
        this.auteur,
        this.legende,
        super.temporisation = 500,
        super.estUnELementBloquant = false, // L'indice ne doit pas bloquer la grille
      });

  @override
  ElementDeConversationWidget getWidget({
    ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      IndiceImageMessage(
        image: image,
        imageFocus: imageDeBase,
        auteur: auteur,
        legende: legende,
        theme: theme,
      );
}