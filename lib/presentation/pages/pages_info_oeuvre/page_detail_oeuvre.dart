import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/audioAnecdote/audio_anecdote_cubit.dart';
import 'package:visite_musee/presentation/cubit/bool_cubit.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/molecules/barre_boutons_detail_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/organismes/contenu_detail_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/organismes/popup_info.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_multi_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/presentation/widgets/templates/template_page_panneau.dart';
import 'package:visite_musee/textes/textes_messages_parcours.dart';

class PageDetailOeuvre extends StatelessWidget {
  const PageDetailOeuvre({
    required this.oeuvre,
    required this.dansParcours,
    super.key,
    this.dansGrilleOeuvres = false,
  });

  final Oeuvre oeuvre;
  final bool dansParcours;

  final bool dansGrilleOeuvres;

  @override
  Widget build(final BuildContext context) {
    final BoolCubit popupConfirmationHorsParcoursVisible = BoolCubit(false);

    final ConversationCubit conversationConfirmationHorsParcours =
        ConversationCubit(
      elementsAAfficher: <ElementDeConversation>[
        ConversationElementTexteMessage(
          temporisation: 0,
          TextesMessagesParcours.obtenirMessageHorsParcours(),
        ),
        ConversationElementMultiBouton(
          <BoutonPourConversation>[
            BoutonPourConversation(
              TextesMessagesParcours.obtenirMessageHorsParcoursNon(),
              () {
                Navigator.pop(context);
              },
              AppCouleurs.gris,
              AppCouleurs.blanc,
            ),
            BoutonPourConversation(
              TextesMessagesParcours.obtenirMessageHorsParcoursOui(),
              popupConfirmationHorsParcoursVisible.toggle,
              AppCouleurs.principale,
              AppCouleurs.blanc,
            ),
          ],
        ),
      ],
      theme: ConversationTheme.SOMBRE,
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );

    // Si oeuvre pas dans le parcours en cours alors on affiche la popup de confirmation
    if (!dansParcours &&
        context.read<ParcoursCubit>().state is ParcoursEnCoursState) {
      popupConfirmationHorsParcoursVisible.toggle();
    }

    return BlocProvider<BoolCubit>(
      create: (final BuildContext context) =>
          popupConfirmationHorsParcoursVisible,
      child: Stack(
        children: <Widget>[
          TemplatePagePanneau(
            nomOeuvre: oeuvre.nom,
            dateOeuvre: oeuvre.date,
            auteurOeuvre: oeuvre.auteur,
            barreBoutons: BarreBoutonsDetailOeuvre(oeuvre: oeuvre),
            contenu: ContenuDetailOeuvre(
              oeuvre: oeuvre,
              dansParcours: dansParcours,
              dansGrilleOeuvres: dansGrilleOeuvres,
            ),
            image: oeuvre.imagePrincipale,
            onBackPressed: () async {
              await BlocProvider.of<AudioAnecdoteCubit>(context)
                  .supprimerChaqueAudioPlayer();
              Navigator.pop(context);
            },
          ),
          // Popup si l'utilisateur tente de scanner une oeuvre qui n'est pas dans le parcours
          BlocBuilder<BoolCubit, bool>(
            builder: (
              final BuildContext context,
              final bool afficherPopupConfirmationHorsParcours,
            ) {
              if (afficherPopupConfirmationHorsParcours) {
                return Stack(
                  children: <Widget>[
                    Container(
                      height: 100.h,
                      width: 100.h,
                      color: AppCouleurs.noir.withOpacity(0.85),
                    ),
                    Center(
                      child: PopupInfo(
                        body: Conversation(
                          conversationCubit:
                              conversationConfirmationHorsParcours,
                          scrollable: false,
                        ),
                        hauteur: Device.screenType == ScreenType.tablet
                            ? 33.h
                            : 50.h,
                      ),
                    ),
                  ],
                );
              }

              return Container();
            },
          ),
        ],
      ),
    );
  }
}
