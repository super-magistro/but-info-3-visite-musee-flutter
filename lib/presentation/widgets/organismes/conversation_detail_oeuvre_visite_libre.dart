// ignore_for_file: public_member_api_docs, constant_identifier_names, prefer_const_constructors_in_immutables
import 'package:flutter/material.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_multi_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/espacements/element_espacement_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_action.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_image_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/textes/textes_messages_oeuvre.dart';
import 'package:visite_musee/utils/guidage_message_builder.dart';

class ConversationDetailOeuvreVisiteLibre extends StatelessWidget {
  ConversationDetailOeuvreVisiteLibre({
    required this.oeuvre,
    required this.afficherBoutonScan,
    super.key,
  });

  final Oeuvre oeuvre;
  final void Function() afficherBoutonScan;

  late final ConversationCubit conversationCubit;

  void afficherAnecdote() {
    conversationCubit
      ..supprimerDernierMessage()
      ..passerMessages(5)
      ..attendreProchainMessage();
  }

  void afficherLocalisation() {
    conversationCubit
      ..supprimerDernierMessage()
      ..attendreProchainMessage();
  }

  List<ElementDeConversation> get loc {
    final List<ElementDeConversation> elements = <ElementDeConversation>[
      ConversationElementTexteMessage(
        oeuvre.localisation ??
            TextesMessagesOeuvre
                .obtenirMessageGuidageGrilleOeuvreLocalisationParDefaut(),
        temporisation: 0,
      ),
    ];

    if (oeuvre.imageLocalisation != null) {
      elements.add(ConversationElementImageMessage(oeuvre.imageLocalisation!));
    }

    elements..add(
      ConversationElementTexteMessage(
        TextesMessagesOeuvre.obtenirMessageScanQRCode(),
      ),
    )
    ..add(const ElementEspacementConversation(
      hauteur: 100,
    ),)
    ..add(
      ConversationElementAction(
        action: afficherBoutonScan,
        temporisation: 200,
        estUnELementBloquant: true,
      ),
    );

    return elements;
  }

  @override
  Widget build(final BuildContext context) {
    conversationCubit = ConversationCubit(
        elementsAAfficher: <ElementDeConversation>[
          if (oeuvre.anecdotesHorsParcours.isNotEmpty)
            ConversationElementTexteMessage(
              TextesMessagesOeuvre.obtenirMessageDebutGuidageGrilleOeuvre(
                oeuvre.nom,
              ),
              temporisation: 0,
            )
          else
            ConversationElementTexteMessage(
              TextesMessagesOeuvre
                  .obtenirMessageDebutGuidageGrilleOeuvreSansAnecdote(
                oeuvre.nom,
              ),
              temporisation: 0,
            ),
          ConversationElementMultiBouton(
            <BoutonPourConversation>[
              if (oeuvre.anecdotesHorsParcours.isNotEmpty)
                BoutonPourConversation(
                  TextesMessagesOeuvre
                      .obtenirMessageGuidageGrilleOeuvreInformations(),
                  afficherAnecdote,
                  AppCouleurs.principale,
                  AppCouleurs.blanc,
                ),
              BoutonPourConversation(
                TextesMessagesOeuvre
                    .obtenirMessageGuidageGrilleOeuvreLocalisation(),
                afficherLocalisation,
                AppCouleurs.principale,
                AppCouleurs.blanc,
              ),
            ],
            uneSeulActivation: false,
          ),
          ...loc,
          ...genererMessagesAnecdote(
            listAnecdotes: oeuvre.anecdotesHorsParcours,
            callbackProchaineAnecdote: () {
              conversationCubit
                ..supprimerDernierMessage()
                ..attendreProchainMessage();
            },
            callbackFinAnecdote: () {
              Navigator.pop(context);
            },
            callbackDebutLocalisation: afficherLocalisation,
          ),
          ...loc,
        ],
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',);

    return Conversation(
      conversationCubit: conversationCubit,
      scrollable: false,
    );
  }
}
