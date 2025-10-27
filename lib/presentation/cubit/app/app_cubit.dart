import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/app/app_state.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class AppCubit extends Cubit<AppState> {
  AppCubit() : super(AppState());

  void utilisateurAFiniTutoAuProgramme() {
    emit(AppState(tutoAuProgrammeFini: true));
  }

  Conversation getTutoAuProgrammeConversation(
    final VoidCallback callBackFinTuto,
    final BuildContext context,
  ) {
    late ConversationCubit conversation;

    void actionBoutonsTuto() {
      conversation
        ..nettoyerConversation()
        ..forcerProchainMessage();
    }

    // Pour la conversation on ne peux pas faire d'inline return car parfois on doit utiliser la conversation elle meme dans le callback de ces éléments (les boutons notamment)
    // ignore: join_return_with_assignment
    conversation = ConversationCubit(
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
      elementsAAfficher: <ElementDeConversation>[
        const ConversationElementTexteMessage(
          'Tu peux retrouver ici ta progression dans le parcours.',
          temporisation: 0,
        ),
        ConversationElementBouton(
          'Super !',
          AppCouleurs.principale,
          AppCouleurs.blanc,
          actionBoutonsTuto,
          estUnELementBloquant: true,
        ),
        const ConversationElementTexteMessage(
          temporisation: 0,
          'Tu peux revenir aux œuvres déjà scannées ou aller directement à celles qui t’intéressent.',
        ),
        ConversationElementBouton(
          "J'ai compris",
          AppCouleurs.principale,
          AppCouleurs.blanc,
          actionBoutonsTuto,
          estUnELementBloquant: true,
        ),
        const ConversationElementTexteMessage(
          temporisation: 0,
          'Je te conseille quand même de suivre le parcours que je t’ai préparé, en fermant ce panneau !',
        ),
        ConversationElementBouton(
          'Merci ${getIt<PublicationCubit>().musee?.nomAvatar ?? ''} !',
          AppCouleurs.principale,
          AppCouleurs.blanc,
          () async {
            utilisateurAFiniTutoAuProgramme();
            Timer(const Duration(milliseconds: 250), callBackFinTuto);
          },
          estUnELementBloquant: true,
        ),
      ],
      theme: ConversationTheme.CLAIR,
    );

    return Conversation(
      conversationCubit: conversation,
      scrollable: false,
    );
  }
}
