import 'package:flutter/material.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ContenuPopupAucuneOeuvre extends StatelessWidget {
  const ContenuPopupAucuneOeuvre({
    super.key,
  });

  @override
  Widget build(final BuildContext context) {
    final List<ElementDeConversation> elementsAAfficher =
        <ElementDeConversation>[
      const ConversationElementTexteMessage(
        "Mais où vas-tu ?, il n'y a pas d'oeuvre ici",
        temporisation: 0,
      ),
      const ConversationElementTexteMessage(
        "Retourne à l'aventure et trouve une oeuvre à découvrir",
      ),
      ConversationElementBouton(
        "Retour à l'aventure",
        AppCouleurs.principale,
        Colors.white,
        () => Navigator.pop(context),
      ),
    ];
    final Conversation conversation = Conversation(
      conversationCubit: ConversationCubit(
        elementsAAfficher: elementsAAfficher,
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
      ),
      scrollable: false,
    );

    return Column(
      children: <Widget>[
        conversation,
      ],
    );
  }
}
