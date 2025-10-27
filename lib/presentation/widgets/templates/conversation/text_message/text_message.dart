import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/utils/text_formatter.dart';

class TextMessage extends ElementDeConversationWidget {
  const TextMessage({
    required this.message,
    super.key,
    this.theme = ConversationTheme.SOMBRE,
  });

  final String message;
  final ConversationTheme theme;

  @override
  Widget build(final BuildContext context) => DecoratedBox(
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
}
