import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/repository/parcours_repository.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/routes/app_router.dart';
import 'package:visite_musee/utils/anecdotes_messages_builder.dart';

import '../../../domain/models/parcours_scenarise.dart';
import '../../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';

class ConversationDetailOeuvreParcours extends StatelessWidget {
  ConversationDetailOeuvreParcours({
    required this.oeuvre,
    super.key,
  });

  final Oeuvre oeuvre;

  late final ConversationCubit conversationCubit;

  @override
  Widget build(final BuildContext context) {
    final ParcoursState parcoursState = context.read<ParcoursCubit>().state;

    final parcours = parcoursState.parcours;

    if (parcours == null) return const SizedBox();

    final OeuvreParcours? oeuvreDansLeParcours = parcours.listeOeuvres
        .where((e) => e.oeuvre?.id == oeuvre.id)
        .firstOrNull;

    final bool estDerniereOeuvre = parcours.listeOeuvres.isNotEmpty &&
        parcours.listeOeuvres.last.oeuvreId == oeuvre.id;

    Parcours? parcoursSuggere;
    final String? idSuggere = parcours.idSuggere;
    final musee = getIt<PublicationCubit>().musee;

    if (musee != null && idSuggere != null && idSuggere.isNotEmpty) {
      parcoursSuggere =
          ParcoursRepository().recupererOeuvresParcours(idSuggere, musee);
    }

    final anecdoteMessagesBuilder = AnecdoteMessagesBuilder(
        parcoursState: parcoursState,
        oeuvreParcours: oeuvreDansLeParcours,
        oeuvre: oeuvre,
        estDerniereOeuvre: estDerniereOeuvre,
        estDansParcours: true,
        naviguerVersFinDeParcours: () async {
          // --- NOUVEAU : CONDITION SELON LE TYPE DE PARCOURS ---
          if (parcours.isScenarise) {
            // Parcours Scénarisé : On lance le quiz final
            final bool? resultatQuiz = await Navigator.pushNamed(
              context,
              '/page_quiz_final',
              arguments: PageFinParcoursConversationArguments(
                parcours: parcours,
                parcoursSuggere: parcoursSuggere,
                aGagne: true,
              ),
            ) as bool?;

            print("RESULTAT QUIZ : $resultatQuiz");
            if (context.mounted && resultatQuiz != null) {
              Navigator.pushReplacementNamed(
                context,
                '/page_fin_parcours_conversation',
                arguments: PageFinParcoursConversationArguments(
                  parcours: parcours,
                  parcoursSuggere: parcoursSuggere,
                  aGagne: resultatQuiz,
                ),
              );
            }
          } else {
            // Parcours Classique : On navigue directement vers la conversation de fin
            Navigator.pushNamed(
              context,
              '/page_fin_parcours_conversation',
              arguments: PageFinParcoursConversationArguments(
                parcours: parcours,
                parcoursSuggere: parcoursSuggere,
                aGagne:
                    true, // Valeur par défaut car pas de notion de victoire/défaite ici
              ),
            );
          }
        },
        continuerParcours: () async {
          await context
              .read<ParcoursCubit>()
              .continuerParcours(oeuvre.id, context);
        },
        continuerConversationAction: () {
          conversationCubit
            ..supprimerDernierMessage()
            ..attendreProchainMessage();
        },
        passerOeuvre: () async {
          context.read<ParcoursCubit>().allerOeuvreSuivante();
          await Navigator.pushNamed(
            context,
            '/page_oeuvre_conversation',
            arguments: PageDetailParcoursArguments(
              context.read<ParcoursCubit>().state.parcours!.isScenarise
                  ? InfosCarteParcours.fromScenarise(context
                      .read<ParcoursCubit>()
                      .state
                      .parcours! as ParcoursScenarise)
                  : InfosCarteParcours.fromParcours(context
                      .read<ParcoursCubit>()
                      .state
                      .parcours! as Parcours),
              false,
              context.read<ParcoursCubit>().state.parcours!.isScenarise,
            ),
          );
        },
        faireQuiz: () async {
          if (context.read<ParcoursCubit>().state.parcours!.isScenarise) {
            await Navigator.pushNamed(
              context,
              '/page_quiz_conversation',
              arguments: PageQuizConversationArguments(
                getIt<PublicationCubit>().musee!,
              ),
            );
          }
        },
        onAnecdoteLue: () {
          context.read<ParcoursCubit>().marquerAnecdoteCommeLue();
        });

    conversationCubit = ConversationCubit(
        elementsAAfficher: anecdoteMessagesBuilder
            .genererMessagesAnecdote(parcours.isScenarise, () {
          return context.read<ParcoursCubit>().aLuAuMoinsUneAnecdote();
        }),
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: musee?.urlAvatar ?? '');

    return BlocListener<ParcoursCubit, ParcoursState>(
      listener: (context, state) {
        final parcoursCubit = context.read<ParcoursCubit>();
        final bool aLu = parcoursCubit.aLuAuMoinsUneAnecdote();
        conversationCubit.mettreAJourMessages(
          anecdoteMessagesBuilder.genererMessagesAnecdote(
            parcours.isScenarise,
            () => aLu,
          ),
        );
      },
      child: Conversation(
        conversationCubit: conversationCubit,
        scrollable: false,
      ),
    );
  }
}
