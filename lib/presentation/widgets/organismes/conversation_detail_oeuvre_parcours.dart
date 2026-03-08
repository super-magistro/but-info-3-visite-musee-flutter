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
        print("Navigation vers le Quiz Final - parcours suggéré : $parcoursSuggere");

        // 1. On lance le Quiz et on attend le résultat (aGagne)
        // Note: On utilise pushNamed sans arguments si ta page Quiz utilise le BlocBuilder
        // ou on passe les arguments si nécessaire.
        final bool? resultatQuiz = await Navigator.pushNamed(
          context,
          '/page_quiz_final',
          arguments: PageFinParcoursConversationArguments(
            parcours: parcours,
            parcoursSuggere: parcoursSuggere,
            aGagne: true, // Valeur par défaut, sera écrasée par le résultat du quiz
          ),
        ) as bool?;

        // 2. Une fois le quiz terminé, on redirige vers la conversation de fin
        // avec le VRAI résultat (victoire ou défaite après 3 erreurs)
        if (context.mounted && resultatQuiz != null) {
          Navigator.pushReplacementNamed(
            context,
            '/page_fin_parcours_conversation',
            arguments: PageFinParcoursConversationArguments(
              parcours: parcours,
              parcoursSuggere: parcoursSuggere,
              aGagne: resultatQuiz, // On passe le score réel ici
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
    );

    conversationCubit = ConversationCubit(
        elementsAAfficher: anecdoteMessagesBuilder.genererMessagesAnecdote(),
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: musee?.urlAvatar ?? '');

    return Conversation(
      conversationCubit: conversationCubit,
      scrollable: false,
    );
  }
}
