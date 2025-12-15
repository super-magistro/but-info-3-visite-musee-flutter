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
import 'package:visite_musee/presentation/widgets/organismes/Responses_list.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_multi_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_espacement.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_gallerie_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_reponses.dart';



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

  String? _selectedSuspectId;

  Set<String> _eliminatedSuspectsIds = {};

  // NOUVEAU : La bonne réponse (à définir selon l'énigme)
  final String _correctSuspectId = 'orangutan';

  final List<Map<String, dynamic>> suspectsData = [
    {
      'id': 'chimpanzee',
      'name': 'Le Chimpanzé',
      // Assurez-vous d'avoir une image nommée 'chimpanzee.png' dans votre dossier d'assets
      'imagePath': 'assets/data/images/1a6b5d0dea10a56c25c48ee03e8fb592.png',
      'borderColor': Colors.red,
    },
    {
      'id': 'orangutan',
      'name': "L'Orang-Outan",
      // Assurez-vous d'avoir une image nommée 'orangutan.png' dans votre dossier d'assets
      'imagePath': 'assets/data/images/0b992a24c22a642789d307bc7c3ca705.png',
      // Utilisation d'un bleu distinctif
      'borderColor': Colors.blue,
    },
    {
      'id': 'lemur',
      'name': 'Le Lémurien',
      // Assurez-vous d'avoir une image nommée 'lemur.png' dans votre dossier d'assets
      'imagePath': 'assets/data/images/1b78c84a09553a045d21a21cd364d068.png',
      // Utilisation d'un vert lime ou jaune vif
      'borderColor': Colors.limeAccent,
    },
    {
      'id': 'shark',
      'name': 'Le Requin',
      // Assurez-vous d'avoir une image nommée 'shark.png' dans votre dossier d'assets
      'imagePath': 'assets/data/images/1bc110119cd0189c60e703a5a677f94e.png',
      // Utilisation d'un turquoise ou cyan
      'borderColor': Colors.green,
    },
  ];

  @override
  @override
  void initState() {
    super.initState();
    final List<ElementDeConversation> elementsAAfficher =
    <ElementDeConversation>[
      ConversationElementTexteMessage(
        'Félicitations, tu as atteint la fin du parcours **${widget.nomParcours} !',
        temporisation: 0,
      ),
      ConversationElementTexteMessage(
        "Voici nos 4 suspects potentiels, selon toi qui a kidnappé mon meilleur ami Wilson ?",
        temporisation: 500,
      ),

      // Le Quiz est le dernier élément de cette liste initiale
      ConversationElementResponsesList(
        suspectsData: suspectsData,
        selectedSuspectId: _selectedSuspectId,
        eliminatedSuspectsIds: _eliminatedSuspectsIds,
        // La temporisation est importante ici. 0 est souvent mieux pour un élément interactif.
        temporisation: 0,

        onSuspectSelected: (suspectId) {
          setState(() {
            // 1. Gérer la sélection/désélection normale
            if (_selectedSuspectId == suspectId) {
              _selectedSuspectId = null; // Désélectionner
            } else {
              _selectedSuspectId = suspectId; // Sélectionner
            }

            // 2. Gérer l'élimination (si la sélection est finale/confirmée)
            // *Pour l'instant, nous allons griser tout ce qui n'est pas correct lors du clic.*

            // Si le suspect cliqué n'est PAS le bon et n'est PAS déjà éliminé
            if (suspectId != _correctSuspectId && !_eliminatedSuspectsIds.contains(suspectId)) {
              // Ajouter à la liste des éliminés
              _eliminatedSuspectsIds.add(suspectId);
              // On désélectionne également immédiatement pour ne garder que la case grisée
              _selectedSuspectId = null;
            }

            // OPTIONNEL : Si c'est la bonne réponse, on peut la laisser sélectionnée et gérer le succès
            // else if (suspectId == _correctSuspectId) {
            //    // Logique de succès : navigation, validation, etc.
            // }
          });

        },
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
