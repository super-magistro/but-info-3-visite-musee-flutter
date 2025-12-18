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
    final OeuvreParcours? oeuvreDansLeParcours;
    late final Parcours? parcoursSuggere;
    late final bool estDerniereOeuvre;
    final ParcoursState parcoursState = context.read<ParcoursCubit>().state;

    oeuvreDansLeParcours = parcoursState.parcours?.oeuvres
        .map((final OeuvreParcours e) => e as OeuvreParcours?)
        .firstWhere(
          (final OeuvreParcours? oeuvreParcours) =>
              oeuvreParcours?.oeuvre?.id == oeuvre.id,
          orElse: () => null,
        );
    estDerniereOeuvre = parcoursState.parcours!.oeuvres.any(
          (final OeuvreParcours oeuvreParcours) =>
              oeuvreParcours.oeuvreId == oeuvre.id,
        ) &&
        oeuvre.id == parcoursState.parcours!.oeuvres.last.oeuvreId;

    final String? idParcoursSuggere = BlocProvider.of<ParcoursCubit>(context)
        .state
        .parcours
        ?.idParcoursSuggere;

    if (getIt<PublicationCubit>().musee != null) {
      parcoursSuggere = (idParcoursSuggere != '')
          ? ParcoursRepository().recupererOeuvresParcours(
              idParcoursSuggere!,
              getIt<PublicationCubit>().musee!,
            )
          : null;
    }

    final AnecdoteMessagesBuilder anecdoteMessagesBuilder =
        AnecdoteMessagesBuilder(
      parcoursState: parcoursState,
      oeuvreParcours: oeuvreDansLeParcours,
      oeuvre: oeuvre,
      estDerniereOeuvre: estDerniereOeuvre,
      estDansParcours: true,
          naviguerVersFinDeParcours: () async {
            final ParcoursState parcoursState = context.read<ParcoursCubit>().state;

            await Navigator.pushNamed(
              context,
              '/page_fin_parcours_conversation',
              arguments: PageFinParcoursConversationArguments(
                // ✅ Utilisez les variables déjà définies plus haut dans votre build
                parcours: parcoursState.parcours!,
                parcoursSuggere: parcoursSuggere,
                // ✅ Par défaut on met true (ou la logique de votre choix)
                aGagne: true,
              ),
            );
          },
      continuerParcours: () async {
        await BlocProvider.of<ParcoursCubit>(context)
            .continuerParcours(oeuvre.id, context);
      },
      continuerConversationAction: () {
        conversationCubit
          ..supprimerDernierMessage()
          ..attendreProchainMessage();
      },
    );

    // TODO(bastien): Étrange de se servir de urlAvatar du musee pour l'avatar par défaut
    conversationCubit = ConversationCubit(
        elementsAAfficher: anecdoteMessagesBuilder.genererMessagesAnecdote(),
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '');

    return Conversation(
      conversationCubit: conversationCubit,
      scrollable: false,
    );
  }
}
