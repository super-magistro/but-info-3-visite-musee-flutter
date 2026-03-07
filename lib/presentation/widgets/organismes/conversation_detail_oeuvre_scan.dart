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

import '../../../domain/models/parcours.dart';
import '../../../domain/models/parcours_scenarise.dart';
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
        passerOeuvre: () async {
          context
              .read<ParcoursCubit>()
              .allerOeuvreSuivante();
          await Navigator
              .pushNamed(
            context,
            '/page_oeuvre_conversation',
            arguments: PageDetailParcoursArguments(
              context
                  .read<ParcoursCubit>()
                  .state
                  .parcours!
                  .isScenarise
                  ? InfosCarteParcours.fromScenarise(context
                  .read<ParcoursCubit>()
                  .state
                  .parcours! as ParcoursScenarise)
                  : InfosCarteParcours.fromParcours(context
                  .read<ParcoursCubit>()
                  .state
                  .parcours! as Parcours),
              false,
              context
                  .read<ParcoursCubit>()
                  .state
                  .parcours!
                  .isScenarise,
            ),
          );
        },
        faireQuiz: () async {
          if (context.read<ParcoursCubit>().state.parcours!.isScenarise) {
            await Navigator.pushNamed(
              context,
              '/page_quiz_conversation',
              arguments: PageQuizConversationArguments(
                // On suppose que le musée est accessible via votre injection de dépendance
                getIt<PublicationCubit>().musee!,
              ),
            );
          }
        },
        onAnecdoteLue: () {
          context.read<ParcoursCubit>().marquerAnecdoteCommeLue();
        }
    );

    // TODO(bastien): Étrange de se servir de urlAvatar du musee pour l'avatar par défaut
    conversationCubit = ConversationCubit(
        elementsAAfficher: anecdoteMessagesBuilder.genererMessagesAnecdote(context.read<ParcoursCubit>().state.parcours!.isScenarise, () {
          return context.read<ParcoursCubit>().aLuAuMoinsUneAnecdote();
        }),
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '');

    return Conversation(
      conversationCubit: conversationCubit,
      scrollable: false,
    );
  }
}
