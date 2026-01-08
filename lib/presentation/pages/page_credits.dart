import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/credit_photo.dart';
import 'package:visite_musee/presentation/widgets/molecules/grille_logo_credits.dart';
import 'package:visite_musee/presentation/widgets/organismes/barre_du_haut.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_action.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class PageCredits extends StatefulWidget {
  const PageCredits({
    required this.musee,
    super.key,
  });

  final Musee musee;

  @override
  State<PageCredits> createState() => _PageCredits();
}

class _PageCredits extends State<PageCredits> {
  late Musee musee;
  late Conversation conversation;
  bool conversationTerminee = false;

  final ScrollController scrollController = ScrollController();

  final Map<String, String> imagesGaleries = <String, String>{
    'assets/logos/alienor.png': 'Aliénor.org - Conseil des musées',
    'assets/logos/romain.jpg': 'Mec super moche',
    'assets/logos/univ.png': 'Université de La Rochelle',
    'assets/logos/prefet.png': 'Prefecture Nouvelle-Aquitaine',
    'assets/logos/canope.jpg': 'Réseau Canopé',
    'assets/logos/aria.jpg': 'Association Aria',
    'assets/logos/cap_science.jpg': 'Cap Sciences',
    'assets/logos/akenlab.png': 'Akenlab',
    'assets/logos/izenah.png': 'I-zenah',
  };

  @override
  void initState() {
    super.initState();
    imagesGaleries['assets/identite_musee/musee-logo.png'] = widget.musee.nom;
    final List<ElementDeConversation> elementsAAfficher =
        <ElementDeConversation>[
      const ConversationElementTexteMessage(
        'Visite musée est un projet collaboratif du consortium J’peux pas, j’ai musée ! J’peux pas, j’ai musée est un regroupement de plusieurs partenaires institutionnels visant à développer des produits numériques pour les musées. Chaque partenaire apporte ainsi ses compétences respectives dans un processus de co-construction collective. https://www.jpeuxpasjaimusee.org/',
        temporisation: 0,
      ),
      const ConversationElementTexteMessage(
        "L'application a été développée par des étudiants de BUT informatique de l'Université de La Rochelle avec le soutien technique des sociétés Akenlab et I-zenah.",
      ),
      ConversationElementTexteMessage(
        'Le contenu de cette application est assuré par le ${widget.musee.nom}.',
      ),
      ConversationElementAction(
        action: () {
          WidgetsBinding.instance.addPostFrameCallback((final _) async {
            setState(() {
              conversationTerminee = true;
            });
          });
        },
      ),
    ];
    conversation = Conversation(
      scrollable: false,
      conversationCubit: ConversationCubit(
        estUneListeImbriquee: true,
        elementsAAfficher: elementsAAfficher,
        theme: ConversationTheme.SOMBRE,
        avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
      ),
    );
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
        backgroundColor: AppCouleurs.noir,
        body: SizedBox(
          height: 100.h,
          width: 100.w,
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                const BarreDuHaut(titre: 'Crédits'),
                conversation,
                if (conversationTerminee)
                  SizedBox(
                    width: 100.w,
                    height: 100.h,
                    child: Column(
                      children: [
                        Flexible(
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: AppEspacements.moyenGrand,
                              right: AppEspacements.moyenGrand,
                              top: AppEspacements.moyenGrand,
                            ),
                            child: GrilleLogoCredits(
                              logos: imagesGaleries,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            left: AppEspacements.petit,
                            bottom: AppEspacements.moyenGrand,
                            right: AppEspacements.petit,
                            top: AppEspacements.moyenGrand,
                          ),
                          child: CreditPhoto(
                            credits: widget.musee.creditsPhoto,
                          ),
                        )
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}
