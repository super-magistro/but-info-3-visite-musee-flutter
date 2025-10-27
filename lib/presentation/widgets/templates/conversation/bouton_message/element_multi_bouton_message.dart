import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/boutons_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementMultiBouton extends ElementDeConversation {
  ConversationElementMultiBouton(
    List<BoutonPourConversation> this.boutons, {
    super.estUnELementBloquant = true,
    super.temporisation = 0,
    bool this.uneSeulActivation = true,
    super.peutPorterUnAvatar = false,
  }) {
    for (final BoutonPourConversation bouton in boutons) {
      final VoidCallback currentCallback = bouton.callback;
      bouton.callback = () {
        if (!(dejaActive && uneSeulActivation)) {
          currentCallback();
          dejaActive = true;
        }
      };
    }
  }

  List<BoutonPourConversation> boutons;

  final bool uneSeulActivation;
  bool dejaActive = false;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      BoutonsMessage(boutons: boutons);
}
