import 'package:flutter/material.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/domain/repository/parcoursScenarises_repository.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcoursScenarise/parcoursScenarise_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_gallerie_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../../../routes/app_router.dart';
import '../../cubit/parcours/parcours_cubit.dart';

class LancementParcoursConversation extends StatefulWidget {
  const LancementParcoursConversation({
    required this.description,
    required this.oeuvres,
    required this.isParcoursScenarise,
    this.infos,
    this.setAlerteActive,
    super.key,
  });

  final List<OeuvreParcours> oeuvres;
  final String description;
  final Function? setAlerteActive;
  final InfosCarteParcours? infos;
  final bool isParcoursScenarise;



  @override
  State<LancementParcoursConversation> createState() =>
      _LancementParcoursConversationState();
}

class _LancementParcoursConversationState
    extends State<LancementParcoursConversation> {
  late ConversationCubit conversation;

  @override
  void initState() {
    super.initState();

    print("infos: ${widget.infos?.titre}");

    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: <ElementDeConversation>[
        ConversationElementTexteMessage(widget.description, temporisation: 0),
        const ConversationElementTexteMessage(
          'Voici un aperçu des œuvres que tu croiseras sur ce parcours...',
        ),
        ConversationElementGallerie(
          widget.oeuvres
              .map(
                (final OeuvreParcours oeuvreParcours) =>
                    oeuvreParcours.oeuvre!.imagePrincipale.nom,
              )
              .toList(),
        ),
        const ConversationElementTexteMessage(
          'Es-tu prêt à te lancer dans ce parcours ?',
        ),
        ConversationElementBouton(
            "Oui, c'est parti !", AppCouleurs.principale, AppCouleurs.blanc,
            () async {
            print("navigation - lancement du parcours, parcours scénarisé ? ${widget.isParcoursScenarise}");
          await Navigator.pushNamedAndRemoveUntil(
            context,
            '/page_oeuvre_conversation',
            (final Route<dynamic> route) => false,
            arguments: PageDetailParcoursArguments(
              widget.infos!,
              true,
              (widget.isParcoursScenarise) ? true : false,
            ),
          );
        }),
      ],
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );
  }

  @override
  Widget build(final BuildContext context) => Container(
        padding: EdgeInsets.only(
          top: AppEspacements.moyenGrand,
        ),
        child: Conversation(
          conversationCubit: conversation,
          scrollable: true,
        ),
      );
}
