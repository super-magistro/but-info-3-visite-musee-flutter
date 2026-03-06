import 'package:flutter/foundation.dart';
import 'package:visite_musee/domain/models/anecdotes.dart';
import 'package:visite_musee/domain/models/message.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/presentation/cubit/audio/audio_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_multi_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_audio_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_image_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/textes/textes_messages_anecdote.dart';
import 'package:visite_musee/textes/textes_messages_parcours.dart';

class AnecdoteMessagesBuilder {
  final ParcoursState parcoursState;
  final OeuvreParcours? oeuvreParcours;
  final Oeuvre oeuvre;
  final bool estDerniereOeuvre;
  final bool estDansParcours;
  final void Function() naviguerVersFinDeParcours;
  final void Function() continuerParcours;
  final void Function() continuerConversationAction;
  final void Function() passerOeuvre;

  AnecdoteMessagesBuilder({
    required ParcoursState this.parcoursState,
    required OeuvreParcours? this.oeuvreParcours,
    required Oeuvre this.oeuvre,
    required bool this.estDerniereOeuvre,
    required bool this.estDansParcours,
    required void Function() this.naviguerVersFinDeParcours,
    required void Function() this.continuerParcours,
    required void Function() this.continuerConversationAction,
    required void Function() this.passerOeuvre,
  });

  List<ElementDeConversation> genererMessagesAnecdote(
      final bool estParcoursScenarise,
  ) {
    final List<ElementDeConversation> listeMessagesAnecdotes =
        <ElementDeConversation>[];
    List<Anecdotes> listeAnecdotes = <Anecdotes>[];
    if (oeuvreParcours?.personnalisation.anecdotes != null &&
        oeuvreParcours!.personnalisation.anecdotes!.isNotEmpty) {
      listeAnecdotes = oeuvreParcours!.personnalisation.anecdotes!;
    } else if (oeuvre.anecdotesHorsParcours.isNotEmpty) {
      listeAnecdotes = oeuvre.anecdotesHorsParcours;
    } else {
      listeMessagesAnecdotes
        ..add(
          ConversationElementTexteMessage(
            TextesMessagesAnecdote.obtenirMessagePasAnecdote(),
          ),
        )
        ..add(
          ConversationElementMultiBouton(
            _boutonPourParcoursBuilder(true, estParcoursScenarise),
            uneSeulActivation: !estDerniereOeuvre,
          ),
        );
    }
    if (listeAnecdotes.isNotEmpty) {
      listeMessagesAnecdotes
        ..add(
          ConversationElementTexteMessage(
            TextesMessagesAnecdote.obtenirMessageIntroAnecdote(
              parcoursState,
              oeuvre,
            ),
            temporisation: 0,
          ),
        )
        ..add(
          ConversationElementMultiBouton(
            _boutonPourParcoursBuilder(false, estParcoursScenarise),
            uneSeulActivation: !estDerniereOeuvre,
          ),
        );
    }
    for (final Anecdotes anecdote in listeAnecdotes) {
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
          if (message.imageDescription != null &&
              message.imageDescription!.isNotEmpty) {
            listeMessagesAnecdotes.add(
              ConversationElementTexteMessage(
                message.imageDescription!,
              ),
            );
          }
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
                auteur: message.audioDescription,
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
      if (listeAnecdotes.last == anecdote) {
        listeMessagesAnecdotes
          ..add(
            ConversationElementTexteMessage(
              TextesMessagesAnecdote.obtenirMessageFinAnecdote(),
              temporisation: temporisationMessagesTransitions,
            ),
          )
          ..add(
            ConversationElementMultiBouton(
              _boutonPourParcoursBuilder(true, estParcoursScenarise),
              uneSeulActivation: !estDerniereOeuvre,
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
            ConversationElementMultiBouton(
              _boutonPourParcoursBuilder(false, estParcoursScenarise),
              uneSeulActivation: !estDerniereOeuvre,
            ),
          );
      }
    }
    return listeMessagesAnecdotes;
  }

  List<BoutonPourConversation> _boutonPourParcoursBuilder(
    final bool estDerniereAnecdote,
    final bool estParcoursScenarise,
  ) {
    final List<BoutonPourConversation> listeBoutons =
        <BoutonPourConversation>[];
    if (estDerniereAnecdote && estDerniereOeuvre) {
      listeBoutons.add(
        BoutonPourConversation(
          TextesMessagesParcours.obtenirMessageFinParcours(),
          naviguerVersFinDeParcours,
          AppCouleurs.principale,
          AppCouleurs.blanc,
        ),
      );
    } else if (estDerniereAnecdote) {
      listeBoutons.add(
        BoutonPourConversation(
          TextesMessagesParcours.obtenirMessagesFinOeuvre(
            parcoursState,
            estDansParcours: estDansParcours,
          ),
          continuerParcours,
          AppCouleurs.principale,
          AppCouleurs.blanc,
        ),
      );
    } else if (estDerniereOeuvre) {
      listeBoutons
        ..add(
          BoutonPourConversation(
            TextesMessagesParcours.obtenirMessageFinParcours(),
            naviguerVersFinDeParcours,
            AppCouleurs.gris,
            AppCouleurs.blanc,
          ),
        )
        ..add(
          BoutonPourConversation(
            TextesMessagesAnecdote.obtenirMessageProchaineAnecdote(),
            continuerConversationAction,
            AppCouleurs.principale,
            AppCouleurs.blanc,
          ),
        );
    } else {
      listeBoutons
        ..add(
          estParcoursScenarise ?
            BoutonPourConversation(
              TextesMessagesAnecdote.obtenirMessagePasserOeuvre(),
              passerOeuvre,
              AppCouleurs.gris,
              AppCouleurs.blanc,
            )
          : BoutonPourConversation(
            TextesMessagesAnecdote.obtenirMessagePasProchaineAnecdote(),
            continuerParcours,
            AppCouleurs.gris,
            AppCouleurs.blanc,
          ),
        )
        ..add(
          BoutonPourConversation(
            TextesMessagesAnecdote.obtenirMessageProchaineAnecdote(),
            continuerConversationAction,
            AppCouleurs.principale,
            AppCouleurs.blanc,
          ),
        );
    }
    return listeBoutons;
  }
}
