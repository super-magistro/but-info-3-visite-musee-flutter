import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementEspacement extends ElementDeConversation {
  const ConversationElementEspacement({
    required this.hauteur,
  }) : super(
          estUnELementBloquant: false,
          temporisation: 0,
        );

  final double hauteur;

  @override
  bool get peutPorterUnAvatar => false;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      _EspacementWidget(hauteur: hauteur);
}

class _EspacementWidget extends StatelessWidget
    implements ElementDeConversationWidget {
  const _EspacementWidget({required this.hauteur});

  final double hauteur;

  @override
  Widget build(final BuildContext context) => SizedBox(height: hauteur);

  @override
  bool get messagePrendTouteLaLargeur => false;
}
