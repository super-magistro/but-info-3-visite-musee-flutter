import 'package:flutter/material.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_gallerie_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class LancementParcoursConversation extends StatefulWidget {
  const LancementParcoursConversation({
    required this.description,
    required this.oeuvres,
    this.setAlerteActive,
    super.key,
  });

  final List<OeuvreParcours> oeuvres;
  final String description;
  final Function? setAlerteActive;

  @override
  State<LancementParcoursConversation> createState() =>
      _LancementParcoursConversationState();
}

class _LancementParcoursConversationState
    extends State<LancementParcoursConversation> {
  late ConversationCubit conversation;

  @override
  void initState() {
    super.initState();

    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: <ElementDeConversation>[
        ConversationElementTexteMessage(widget.description, temporisation: 0),
        const ConversationElementTexteMessage(
          'Voici un aperçu des œuvres que tu croiseras sur ce parcours...',
        ),
        ConversationElementGallerie(
          widget.oeuvres
              .map(
                (final OeuvreParcours oeuvreParcours) =>
                    oeuvreParcours.oeuvre!.imagePrincipale.nom,
              )
              .toList(),
        ),
        const ConversationElementTexteMessage(
          'Es-tu prêt à te lancer dans ce parcours ?',
        ),
        ConversationElementBouton(
            "Oui, c'est parti !", AppCouleurs.principale, AppCouleurs.blanc,
            () async {
          await Navigator.pushNamedAndRemoveUntil(
            context,
            '/page_oeuvre_conversation',
            (final Route<dynamic> route) => false,
          );
        }),
      ],
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );

    conversation.stream.listen((final dynamic state) {
      if (state.elementsAAfficher.length - 1 == state.elementsVisibles.length && mounted) {
        widget.setAlerteActive!();
      }
    });
  }

  @override
  Widget build(final BuildContext context) => Container(
        padding: EdgeInsets.only(
          top: AppEspacements.moyenGrand,
        ),
        child: Conversation(
          conversationCubit: conversation,
          scrollable: true,
        ),
      );
}
