import 'package:flutter/foundation.dart';
import 'package:visite_musee/domain/models/anecdotes.dart';
import 'package:visite_musee/domain/models/message.dart';
import 'package:visite_musee/presentation/cubit/audio/audio_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_multi_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_audio_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_image_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/textes/textes_messages_anecdote.dart';
import 'package:visite_musee/textes/textes_messages_oeuvre.dart';

List<ElementDeConversation> genererMessagesAnecdote({
  required final List<Anecdotes> listAnecdotes,
  required final void Function() callbackProchaineAnecdote,
  required final void Function() callbackFinAnecdote,
  required final void Function() callbackDebutLocalisation,
}) {
  final List<ElementDeConversation> listeMessagesAnecdotes =
      <ElementDeConversation>[];
  if (listAnecdotes.isNotEmpty) {
    for (final Anecdotes anecdote in listAnecdotes) {
      for (final Message message in anecdote.messages) {
        if (message.texte != null) {
          listeMessagesAnecdotes.add(
            ConversationElementTexteMessage(
              temporisation: (message.ordre == 1) ? 0 : temporisationDefaut,
              message.texte!,
            ),
          );
        } else if (message.imagePrincipale != null) {
          listeMessagesAnecdotes.add(
            ConversationElementImageMessage(
              temporisation: (message.ordre == 1) ? 0 : temporisationDefaut,
              message.imagePrincipale!,
              imageDeBase: message.imageDeBase!,
              auteur: message.auteurImage,
              legende: message.legendeImage,
            ),
          );
        } else if (message.audioAnecdote != null) {
          listeMessagesAnecdotes
            ..add(
              ConversationElementTexteMessage(
                TextesMessagesAnecdote.obtenirMessageTransitionAudio(),
                temporisation: temporisationMessagesTransitions,
              ),
            )
            ..add(
              ConversationElementAudioMessage(
                audio: message.audioAnecdote!,
                audioCubit: AudioCubit(),
                couleur: AppCouleurs.principale,
              ),
            );
        } else {
          if (kDebugMode) {
            listeMessagesAnecdotes.add(
              const ConversationElementTexteMessage('Erreur de contenu'),
            );
          }
        }
      }
      if (anecdote == listAnecdotes.last) {
        listeMessagesAnecdotes
          ..add(
            ConversationElementTexteMessage(
              TextesMessagesAnecdote.obtenirMessageFinAnecdote(),
              temporisation: temporisationMessagesTransitions,
            ),
          )
          ..add(
            ConversationElementMultiBouton(
              <BoutonPourConversation>[
                BoutonPourConversation(
                  TextesMessagesOeuvre.obtenirMessageAutreOeuvre(),
                  callbackFinAnecdote,
                  AppCouleurs.principale,
                  AppCouleurs.blanc,
                ),
                BoutonPourConversation(
                  TextesMessagesOeuvre
                      .obtenirMessageGuidageGrilleOeuvreLocalisation(),
                  callbackDebutLocalisation,
                  AppCouleurs.principale,
                  AppCouleurs.blanc,
                ),
              ],
              uneSeulActivation: false,
            ),
          );
      } else {
        listeMessagesAnecdotes
          ..add(
            ConversationElementTexteMessage(
              TextesMessagesAnecdote.obtenirMessageTransition(),
              temporisation: temporisationMessagesTransitions,
            ),
          )
          ..add(
            ConversationElementBouton(
              TextesMessagesAnecdote.obtenirMessageProchaineAnecdote(),
              AppCouleurs.principale,
              AppCouleurs.blanc,
              callbackProchaineAnecdote,
            ),
          );
      }
    }
    return listeMessagesAnecdotes;
  } else {
    return <ElementDeConversation>[
      ConversationElementTexteMessage(
        TextesMessagesAnecdote.obtenirMessagePasAnecdote(),
      ),
      ConversationElementMultiBouton(
        <BoutonPourConversation>[
          BoutonPourConversation(
            TextesMessagesOeuvre.obtenirMessageAutreOeuvre(),
            callbackFinAnecdote,
            AppCouleurs.principale,
            AppCouleurs.blanc,
          ),
          BoutonPourConversation(
            TextesMessagesOeuvre
                .obtenirMessageGuidageGrilleOeuvreLocalisation(),
            callbackDebutLocalisation,
            AppCouleurs.principale,
            AppCouleurs.blanc,
          ),
        ],
        uneSeulActivation: false,
      ),
    ];
  }
}
