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
import 'package:visite_musee/presentation/widgets/organismes/barre_du_bas_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/barre_du_haut_parcours.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../domain/repository/indice_repository.dart';
import '../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../cubit/indice/indice_cubit.dart';
import '../widgets/organismes/calque.dart';

class PageOeuvreConversation extends StatefulWidget {
  const PageOeuvreConversation({
    super.key,
    this.infos,
    this.isParcoursScenarise = false,
  });

  final InfosCarteParcours? infos;
  final bool isParcoursScenarise;

  @override
  State<PageOeuvreConversation> createState() => _PageOeuvreConversationState();
}

class _PageOeuvreConversationState extends State<PageOeuvreConversation> {
  late ConversationCubit conversation;
  void Function()? onPanelClose;
  final GlobalKey exitKey = GlobalKey();
  final GlobalKey scanKey = GlobalKey();
  bool isAlerteActive = false;
  int etape = 1; // 1 = Calque 1, 2 = Calque 2, 3 = Fini

  @override
  void initState() {
    super.initState();

    final bool oeuvreActuelleEstPremiereOeuvreParcoursScenarise
      = context.read<ParcoursCubit>().getOeuvreActuelle()?.id == context.read<ParcoursCubit>().state.parcours?.listeOeuvres[0].oeuvreId;
    print("oeuvreActuelleEstPremiereOeuvreParcoursScenarise: $oeuvreActuelleEstPremiereOeuvreParcoursScenarise");

    if (widget.isParcoursScenarise && oeuvreActuelleEstPremiereOeuvreParcoursScenarise) {
      isAlerteActive = true;
      etape = 1;
    } else {
      isAlerteActive = false;
      etape = 3;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final indiceCubit = context.read<IndiceCubit>();

      if (!indiceCubit.state.estInitialise) {
        await _chargerIndices();
      }
    });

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
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (premiereOeuvrePasse == false && !appCubit.state.tutoAuProgrammeFini) {
    //     Future.delayed(const Duration(milliseconds: 300), () {
    //       Tutoriel.show(context: context, listeTarget: {
    //         exitKey: "Appuyez ici pour quitter le parcours",
    //         scanKey: "Amusez vous à scanner les QR codes que vous trouverez",
    //       });
    //       appCubit.utilisateurAFiniTutoAuProgramme();
    //     });
    //   }
    // });
  }

  /* We get the clues */
  /* là y on prend l'id du parcours pour plus tard mais pour l'instant on s'en fiche*/
  Future<void> _chargerIndices() async {
    try {
      final parcoursId = context.read<ParcoursCubit>().state.parcours?.idUnique;

      final indices =
          await getIt<IndiceRepository>().loadIndicesForParcours(parcoursId!);

      context.read<IndiceCubit>().initialiserIndices(indices);
    } catch (e, s) {
      debugPrint('❌ Error initializing IndiceCubit: $e\n$s');
    }
  }

  @override
  void dispose() {
    conversation.close();
    super.dispose();
  }

  void passerALetapeSuivante() {
    setState(() {
      if (etape == 1) {
        etape = 2;
      } else {
        isAlerteActive = false;
      }
    });
  }

  @override
  Widget build(final BuildContext context) {
    print("PAGE OEUVRE CONVERSATION");

    String image = "zarafa_introduction_enquête.png";
    String texte = widget.infos?.descriptionCourte ?? "";

    if (etape == 2) {
      image = "zarafa_introduction_enigme.png";
      texte = "Nouvelle énigme !";
    }

    return Calque(
        alerteActive: isAlerteActive,
        nomImage: image,
        texteAlerte: texte,
        texteMission: etape == 2 ? widget.infos?.descriptionLongue : null,
        onTap: passerALetapeSuivante,
        estCalqueIntroduction: etape == 2,
        body: BarreDuBasParcours(
          nomParcours: context.read<ParcoursCubit>().state.parcours?.titre ?? "Mon Parcours",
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
      )),
    );
  }
}
