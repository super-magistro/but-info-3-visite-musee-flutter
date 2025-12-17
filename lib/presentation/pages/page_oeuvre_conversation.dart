import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/app/app_cubit.dart';
import 'package:visite_musee/presentation/cubit/app/app_state.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/utils/tutoriel.dart';
import 'package:visite_musee/presentation/widgets/organismes/calque.dart';
import 'package:visite_musee/presentation/widgets/organismes/barre_du_bas_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/barre_du_haut_parcours.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class PageOeuvreConversation extends StatefulWidget {
  const PageOeuvreConversation({super.key});

  @override
  State<PageOeuvreConversation> createState() => _PageOeuvreConversationState();
}

class _PageOeuvreConversationState extends State<PageOeuvreConversation> {
  late ConversationCubit conversation;
  void Function()? onPanelClose;
  /* keys for the tutoriel */
  final GlobalKey exitKey = GlobalKey();
  final GlobalKey scanKey = GlobalKey();
  bool isAlerteActive = false;

  @override
  void initState() {
    super.initState();

    final ParcoursCubit parcoursCubit = BlocProvider.of<ParcoursCubit>(context);
    final AppCubit appCubit = BlocProvider.of<AppCubit>(context);

    final bool premiereOeuvrePasse = parcoursCubit.state.oeuvreActuelle! >= 1;
    final bool tutoAuProgrammeActif =
        premiereOeuvrePasse && !appCubit.state.tutoAuProgrammeFini;

    const List<ElementDeConversation> conversationTutoAuProgramme =
        <ElementDeConversation>[
      ConversationElementTexteMessage(
        'As-tu vu le bouton **Au Programme** en bas de ton écran ?',
        temporisation: 0,
      ),
      ConversationElementTexteMessage(
        'Appuie sur la flèche pour l’ouvrir avant que l’on reprenne notre parcours !',
        estUnELementBloquant: true,
      ),
    ];

    final List<ElementDeConversation> elementsAAfficher =
        <ElementDeConversation>[
      ...(tutoAuProgrammeActif
          ? conversationTutoAuProgramme
          : <ElementDeConversation>[]),
      ...parcoursCubit.getConversation(),
      // ConversationElementEspacement(hauteur: 20.sp),
    ];

    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: elementsAAfficher,
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );

    if (!premiereOeuvrePasse) {
      conversation.stream.listen((final dynamic state) {
        if (state.elementsAAfficher.length == state.elementsVisibles.length &&
            !isAlerteActive &&
            mounted) {
          setState(() {
            isAlerteActive = true;
          });
        }
      });
    }

    appCubit.stream.listen((final AppState appState) {
      if (appState.tutoAuProgrammeFini && mounted) {
        setState(() {
          onPanelClose = () {
            conversation
              ..attendreProchainMessage()
              ..forcerProchainMessage();
            setState(() {
              onPanelClose = null;
            });
          };
        });
      }
    });

    /* launches the tutoriel when everything is built  */
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (premiereOeuvrePasse == false) {
        Future.delayed(const Duration(milliseconds: 300), () {
          Tutoriel.show(context: context, listeTarget: {
            exitKey: "Appuyez ici pour quitter le parcours",
            scanKey: "Amusez vous à scanner les QR codes que vous trouverez",
          });
        });
      }
    });
  }

  @override
  void dispose() {
    conversation.close();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return Calque(
      onTap: () {
        if (isAlerteActive) {
          setState(() {
            isAlerteActive = false;
          });
        }
      },
      alerteActive: isAlerteActive,
      nomImage: 'zarafa_introduction_enquête.png',
      texteAlerte: 'Oh nan !\nWilson s\'est fait enlever !',
      body: BarreDuBasParcours(
        scanKey: scanKey,
        onPanelClose: onPanelClose,
        body: Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(
              (Device.screenType == ScreenType.tablet) ? 10.h : 15.h,
            ),
            child: BarreDuHautParcours(exitKey: exitKey),
          ),
          backgroundColor: AppCouleurs.noir,
          body: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  height: 100.h,
                  padding: EdgeInsets.only(
                    bottom: 40.sp,
                  ),
                  child: Conversation(
                    conversationCubit: conversation,
                    scrollable: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
