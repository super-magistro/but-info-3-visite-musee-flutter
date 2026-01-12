import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_state.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation_liste.dart';

class Conversation extends StatelessWidget {
  const Conversation({
    required this.conversationCubit,
    required this.scrollable,
    super.key,
    this.onDeblocage,
  });

  final bool scrollable;

  final ConversationCubit conversationCubit;
  final VoidCallback? onDeblocage;

  @override
  Widget build(final BuildContext context) => BlocProvider<ConversationCubit>(
        create: (final BuildContext context) => conversationCubit,
        child: BlocBuilder<ConversationCubit, ConversationState>(
          builder:
              (final BuildContext context, final ConversationState state) =>
                  GestureDetector(
            onTap: conversationCubit.forcerProchainMessage,
            child: ConversationListe(
              scrollable: scrollable,
              listeMessages: state.elementsVisibles,
              listeAvatars: state.listeAvatars,
              afficherAttente: state.afficherAttente,
              estUneListeImbriquee: state.estUneListeImbriquee,
            ),
          ),
        ),
      );
}
