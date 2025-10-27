import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/attente_avatar.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation_liste_item.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';

class ConversationListe extends StatelessWidget {
  ConversationListe({
    required this.listeMessages,
    required this.listeAvatars,
    required this.scrollable,
    required this.afficherAttente,
    required this.estUneListeImbriquee,
    super.key,
  });

  final ScrollController _scrollController = ScrollController();
  final List<ElementDeConversationWidget> listeMessages;
  final List<String?> listeAvatars;
  final bool scrollable;
  final bool afficherAttente;
  final bool estUneListeImbriquee;

  @override
  Widget build(final BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((final _) async {
      if (_scrollController.hasClients &&
          _scrollController.position.hasContentDimensions) {
        await Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          alignment: 1,
        );
      }
    });

    final List<ConversationListeItem> listeColumnMessages = listeMessages
        .asMap()
        .entries
        .map((final MapEntry<int, ElementDeConversationWidget> entry) {
      final int index = entry.key;
      final ElementDeConversationWidget element = entry.value;
      return ConversationListeItem(
        messagePrendTouteLaLargeur: element.messagePrendTouteLaLargeur,
        avatar: listeAvatars[index],
        child: Padding(
          padding: EdgeInsets.only(
            right: AppEspacements.petit,
            top: AppEspacements.petit,
          ),
          child: element,
        ),
      );
    }).toList();

    if (afficherAttente) {
      listeColumnMessages.add(
        ConversationListeItem(
          avatar: null,
          child: Padding(
            padding: EdgeInsets.only(
              right: AppEspacements.petit,
              top: AppEspacements.petit,
            ),
            child: const AttenteAvatar(),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: scrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      controller: _scrollController,
      child: Column(
        children: listeColumnMessages,
      ),
    );
  }
}
