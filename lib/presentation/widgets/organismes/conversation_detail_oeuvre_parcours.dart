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

    // 1. Protection de base : Si pas de parcours en cours, on n'affiche rien
    final parcours = parcoursState.parcours;
    if (parcours == null) return const SizedBox();

    // 2. Récupération sécurisée de l'oeuvre dans le parcours
    final OeuvreParcours? oeuvreDansLeParcours = parcours.listeOeuvres
        .where((e) => e.oeuvre?.id == oeuvre.id)
        .firstOrNull;

    // 3. Calcul sécurisé de la dernière oeuvre
    final bool estDerniereOeuvre = parcours.listeOeuvres.isNotEmpty &&
        parcours.listeOeuvres.last.oeuvreId == oeuvre.id;

    // 4. Gestion sécurisée du parcours suggéré
    Parcours? parcoursSuggere;
    final String? idSuggere = parcours.idSuggere;
    final musee = getIt<PublicationCubit>().musee;

    if (musee != null && idSuggere != null && idSuggere.isNotEmpty) {
      parcoursSuggere =
          ParcoursRepository().recupererOeuvresParcours(idSuggere, musee);
    }

    // 5. Construction des messages
    final anecdoteMessagesBuilder = AnecdoteMessagesBuilder(
      parcoursState: parcoursState,
      oeuvreParcours: oeuvreDansLeParcours,
      oeuvre: oeuvre,
      estDerniereOeuvre: estDerniereOeuvre,
      estDansParcours: true,
      naviguerVersFinDeParcours: () async {
        await Navigator.pushNamed(
          context,
          '/page_fin_parcours_conversation',
          arguments: PageFinParcoursConversationArguments(
            parcours: parcours, // Utilise l'interface
            parcoursSuggere: parcoursSuggere,
            aGagne: true,
          ),
        );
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
