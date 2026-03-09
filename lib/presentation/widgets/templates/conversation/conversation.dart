import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_state.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation_liste.dart';

class Conversation extends StatelessWidget {
  Conversation({
    required this.conversationCubit,
    required this.scrollable,
    super.key,
    this.onDeblocage,
    this.interactionEnabled = true,
  });

  final bool scrollable;
  final ConversationCubit conversationCubit;
  final VoidCallback? onDeblocage;
  final bool interactionEnabled;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ConversationCubit>(
      create: (_) => conversationCubit,
      child: BlocBuilder<ConversationCubit, ConversationState>(
        builder: (context, state) {
          return GestureDetector(
            onTap: interactionEnabled
                ? () {
                    conversationCubit.forcerProchainMessage();
                    if (!state.unElementEstEnCoursDAffichage &&
                        state.elementsAAfficher.length ==
                            state.nombreElementDejaVues) {
                      onDeblocage?.call();
                    }
                  }
                : null,
            child: ConversationListe(
              scrollable: scrollable,
              listeMessages: state.elementsVisibles,
              listeAvatars: state.listeAvatars,
              afficherAttente: state.afficherAttente,
              estUneListeImbriquee: state.estUneListeImbriquee,
            ),
          );
        },
      ),
    );
  }
}
