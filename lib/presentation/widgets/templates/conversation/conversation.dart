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
  });

  final bool scrollable;

  final ConversationCubit conversationCubit;
  final VoidCallback? onDeblocage;

  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(final BuildContext context) {
    Future<void> scrollVersLeBas() async {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }

    return BlocProvider<ConversationCubit>(
        create: (final BuildContext context) => conversationCubit,
        child: SingleChildScrollView(
          controller: _scrollController,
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
        ));
  }
}
