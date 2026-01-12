import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/utils/text_formatter.dart';

import '../conversation.dart';

class TextMessage extends ElementDeConversationWidget {
  const TextMessage({
    required this.message,
    super.key,
    this.theme = ConversationTheme.SOMBRE,
    this.estUnELementBloquant = false,
  });

  final String message;
  final ConversationTheme theme;
  final bool estUnELementBloquant;

  @override
  Widget build(final BuildContext context) {
    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: theme == ConversationTheme.SOMBRE ? sombre : claire,
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(25),
          topRight: Radius.circular(25),
          topLeft: Radius.circular(25),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppEspacements.normal,
          vertical: AppEspacements.petit,
        ),
        child: TextFormatter.formatterTexte(
          message,
          theme == ConversationTheme.CLAIR
              ? AppCouleurs.noir
              : AppCouleurs.blanc,
        ),
      ),
    );
    if (estUnELementBloquant) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque, // makes full area tappable
        onTap: () {
          final conversationWidget =
              context.findAncestorWidgetOfExactType<Conversation>();
          conversationWidget?.onDeblocage?.call();
        },
        child: content,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: content,
    );
  }
}
