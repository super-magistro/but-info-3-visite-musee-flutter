import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/boutons_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementBouton extends ElementDeConversation {
  ConversationElementBouton(
    String this.texte,
    Color this.couleur,
    Color this.texteCouleur,
    VoidCallback this.callback, {
    super.estUnELementBloquant = true,
    super.temporisation = 0,
    bool this.uneSeulActivation = true,
    super.peutPorterUnAvatar = false,
  });

  final String texte;
  final VoidCallback callback;
  final bool uneSeulActivation;
  bool dejaActive = false;

  final Color couleur;
  final Color texteCouleur;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      BoutonsMessage(
        boutons: <BoutonPourConversation>[
          BoutonPourConversation(
            texte,
            () {
              if (!(dejaActive && uneSeulActivation)) {
                dejaActive = true;
                callback();
              }
            },
            couleur,
            texteCouleur,
          ),
        ],
      );
}
