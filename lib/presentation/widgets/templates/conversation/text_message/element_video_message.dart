
import 'package:visite_musee/presentation/utils/video_controller.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/video_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementVideoMessage extends ElementDeConversation {
  const ConversationElementVideoMessage(
    this.videoController,{
    super.estUnELementBloquant,
    super.temporisation,
    super.avatar,
    super.peutPorterUnAvatar = true,
  });

  final VideoController videoController;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      VideoMessage(
        videoController: videoController,
      );
}
