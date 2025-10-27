import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/organismes/popup_info.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class TutorielVisiteLibre extends StatelessWidget {
  const TutorielVisiteLibre({super.key});

  @override
  Widget build(final BuildContext context) => Container(
      color: Colors.black.withOpacity(0),
      height: MediaQuery.of(context).size.height,
      child: PopupInfo(
        body: Conversation(
          scrollable: false,
          conversationCubit: ConversationCubit(
            elementsAAfficher: <ElementDeConversation>[
              ConversationElementTexteMessage(
                'Salut ! Je suis ${getIt<PublicationCubit>().musee?.nomAvatar ?? ''}, ton guide pour la visite libre du musée !',
                temporisation: 0,
              ),
              const ConversationElementTexteMessage(
                'Quand tu verras un QR code lors de ta visite '
                'dans le musée, scanne-le en cliquant sur le bouton _ que tu retrouveras '
                "en bas à droite de l'écran. Et je t'en dirai plus sur l'œuvre !",
              ),
                ConversationElementBouton("Merci pour l'info !",
                    AppCouleurs.principale, AppCouleurs.blanc, () async {
                  Navigator.of(context).pop();
                }),
            ],
            theme: ConversationTheme.CLAIR,
            avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
          ),
        ),
        hauteur: 53.h,
      ),
    );
}
