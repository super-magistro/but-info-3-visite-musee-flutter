import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_multi_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ContenuPopupQuitterParcours extends StatelessWidget {
  const ContenuPopupQuitterParcours({
    required this.nomParcours,
    super.key,
  });

  final String nomParcours;

  @override
  Widget build(final BuildContext context) {
    final List<ElementDeConversation> elementsAAfficher = <ElementDeConversation>[
      ConversationElementTexteMessage(
        'Es-tu sûr de vouloir quitter le parcours **$nomParcours** ?',
        temporisation: 0,
      ),
      ConversationElementMultiBouton(<BoutonPourConversation>[
        BoutonPourConversation(
          'Non',
          () => Navigator.pop(context),
          AppCouleurs.gris,
          Colors.white,
        ),
        BoutonPourConversation(
          'Oui',
          () async {
            BlocProvider.of<ParcoursCubit>(context).reinitialiserParcours();
            await Navigator.pushNamedAndRemoveUntil(
              context,
              '/page_accueil',
              (final Route<dynamic> route) => false,
            );
          },
          AppCouleurs.principale,
          Colors.white,
        ),
      ]),
    ];
    final Conversation conversation = Conversation(
      conversationCubit: ConversationCubit(
        elementsAAfficher: elementsAAfficher,
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
      ),
      scrollable: false,
    );

    return Column(
      children: <Widget>[
        conversation,
      ],
    );
  }
}
