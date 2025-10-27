import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_multi_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_espacement.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_gallerie_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class FinParcoursConversation extends StatefulWidget {
  const FinParcoursConversation({
    required this.nomParcours,
    required this.parcoursSuggere,
    required this.context,
    super.key,
  });

  final String nomParcours;
  final Parcours? parcoursSuggere;
  final BuildContext context;

  Future<void> changerDeParcours(final BuildContext context) async {
    if (getIt<PublicationCubit>().musee != null) {
      BlocProvider.of<ParcoursCubit>(context).reinitialiserParcours();
      BlocProvider.of<ParcoursCubit>(context).lancerParcours(
        parcoursSuggere!.id,
        getIt<PublicationCubit>().musee!,
      );
    }
    await Navigator.pushNamedAndRemoveUntil(
      context,
      '/page_oeuvre_conversation',
      (final Route<dynamic> route) => false,
    );
  }

  List<BoutonPourConversation> boutonPourConversation({
    final Parcours? parcoursSuggere,
  }) {
    final List<BoutonPourConversation> res = <BoutonPourConversation>[];
    if (parcoursSuggere != null) {
      final BoutonPourConversation boutonDecouvrir = BoutonPourConversation(
        'Découvrir le parcours',
        () async {
          await changerDeParcours(context);
        },
        AppCouleurs.principale,
        AppCouleurs.blanc,
      );
      final BoutonPourConversation boutonAccueil = BoutonPourConversation(
        "Retour à l'accueil",
        () async {
          BlocProvider.of<ParcoursCubit>(context).reinitialiserParcours();
          await Navigator.pushNamedAndRemoveUntil(
            context,
            '/page_accueil',
            (final Route<dynamic> route) => false,
          );
        },
        AppCouleurs.gris,
        AppCouleurs.blanc,
      );
      res
        ..add(boutonAccueil)
        ..add(boutonDecouvrir);
    } else {
      final BoutonPourConversation boutonAccueilRose = BoutonPourConversation(
        "Retour à l'accueil",
        () async {
          BlocProvider.of<ParcoursCubit>(context).reinitialiserParcours();
          await Navigator.pushNamedAndRemoveUntil(
            context,
            '/page_accueil',
            (final Route<dynamic> route) => false,
          );
        },
        AppCouleurs.principale,
        AppCouleurs.blanc,
      );
      res.add(boutonAccueilRose);
    }
    return res;
  }

  @override
  State<FinParcoursConversation> createState() =>
      _FinParcoursConversationState();
}

class _FinParcoursConversationState extends State<FinParcoursConversation> {
  late ConversationCubit conversation;

  @override
  @override
  void initState() {
    super.initState();
    final List<ElementDeConversation> elementsAAfficher =
        <ElementDeConversation>[
      ConversationElementTexteMessage(
        'Félicitations, tu as terminé le parcours **${widget.nomParcours} !',
        temporisation: 0,
      ),
      const ConversationElementTexteMessage(
        "J'espère que tu as apprécié cette visite. Tu peux maintenant retourner à l'accueil pour continuer à explorer le musée.",
      ),
    ];

    if (widget.parcoursSuggere != null) {
      elementsAAfficher.addAll(<ElementDeConversation>[
        ConversationElementTexteMessage(
          "Cependant, je te suggère d'aller jeter un œil au parcours **${widget.parcoursSuggere?.titre}**.",
        ),
        ConversationElementTexteMessage(widget.parcoursSuggere!.description),
        const ConversationElementTexteMessage(
          'Voici quelques œuvres que tu pourrais y découvrir :',
        ),
        ConversationElementGallerie(
          widget.parcoursSuggere!.oeuvres
              .map(
                (final OeuvreParcours oeuvreParcours) =>
                    oeuvreParcours.oeuvre!.imagePrincipale.nom,
              )
              .toList(),
        ),
      ]);
    }
    elementsAAfficher
      ..add(
        ConversationElementMultiBouton(
          estUnELementBloquant: false,
          widget.boutonPourConversation(
            parcoursSuggere: widget.parcoursSuggere,
          ),
        ),
      )
      ..add(ConversationElementEspacement(hauteur: 20.sp));


    conversation = ConversationCubit(
        theme: ConversationTheme.SOMBRE,
        elementsAAfficher: elementsAAfficher,
        avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',);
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
