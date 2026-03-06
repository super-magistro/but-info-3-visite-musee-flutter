import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/utils/anecdotes_messages_builder.dart';

import '../../../routes/app_router.dart';

class ConversationDetailOeuvreScan extends StatelessWidget {
  ConversationDetailOeuvreScan({
    required this.oeuvre,
    super.key,
  });

  final Oeuvre oeuvre;

  late final ConversationCubit conversationCubit;

  @override
  Widget build(final BuildContext context) {
    final AnecdoteMessagesBuilder anecdoteMessagesBuilder =
        AnecdoteMessagesBuilder(
      parcoursState: context.read<ParcoursCubit>().state,
      oeuvreParcours: null,
      oeuvre: oeuvre,
      estDerniereOeuvre: false,
      estDansParcours: false,
      naviguerVersFinDeParcours: () {},
      continuerParcours: () async {
        Navigator.pop(context);
      },
      continuerConversationAction: () {
        conversationCubit
          ..supprimerDernierMessage()
          ..attendreProchainMessage();
      },
      passerOeuvre: () {
        context
            .read<ParcoursCubit>()
            .allerOeuvreSuivante();
        Navigator.of(context).pushNamed(
          '/page_oeuvre_conversation',
          arguments: PageDetailParcoursArguments(
            context.read<ParcoursCubit>().state.parcours as InfosCarteParcours,
            false,
            context.read<ParcoursCubit>().state.parcours!.isScenarise
          ),
        );
      }
    );

    // TODO(bastien): Étrange de se servir de urlAvatar du musee pour l'avatar par défaut
    conversationCubit = ConversationCubit(
        elementsAAfficher: anecdoteMessagesBuilder.genererMessagesAnecdote(context.read<ParcoursCubit>().state.parcours!.isScenarise),
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '');

    return Conversation(
      conversationCubit: conversationCubit,
      scrollable: false,
    );
  }
}
