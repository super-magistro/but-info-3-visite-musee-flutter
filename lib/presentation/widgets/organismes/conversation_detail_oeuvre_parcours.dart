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
        print(
            "conversation detail oeuvre parcours - parcours suggéré : ${parcoursSuggere}");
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
      // passerOeuvre: () async => {
      // BlocProvider.of<ParcoursCubit>(
      //     context)
      //     .allerOeuvreSuivante(),
      //     await Navigator
      //         .pushNamedAndRemoveUntil(
      //     context,
      //     '/page_oeuvre_conversation',
      //     (final Route<dynamic> route) =>
      //     false,
      //     ),
      //     },
      passerOeuvre: () async {
        context
            .read<ParcoursCubit>()
            .allerOeuvreSuivante();
        // Navigator.of(context).pushNamed(
        //   '/page_oeuvre_conversation',
        //   arguments: PageDetailParcoursArguments(
        //       context.read<ParcoursCubit>().state.parcours as InfosCarteParcours,
        //       false,
        //       context.read<ParcoursCubit>().state.parcours!.isScenarise
        //   ),
        // );
        await Navigator
            .pushNamed(
          context,
          '/page_oeuvre_conversation',
          arguments: PageDetailParcoursArguments(
            context.read<ParcoursCubit>().state.parcours!.isScenarise
                ? InfosCarteParcours.fromScenarise(context.read<ParcoursCubit>().state.parcours! as ParcoursScenarise)
                : InfosCarteParcours.fromParcours(context.read<ParcoursCubit>().state.parcours!as Parcours),
            false,
            context.read<ParcoursCubit>().state.parcours!.isScenarise,
          ),
        );

      }
    );

    conversationCubit = ConversationCubit(
        elementsAAfficher: anecdoteMessagesBuilder.genererMessagesAnecdote(parcours.isScenarise),
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: musee?.urlAvatar ?? '');

    return Conversation(
      conversationCubit: conversationCubit,
      scrollable: false,
    );
  }
}
