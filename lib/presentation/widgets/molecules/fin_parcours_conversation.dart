import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';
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
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_reponses.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../templates/conversation/text_message/element_indice_message.dart';

class FinParcoursConversation extends StatefulWidget {
  const FinParcoursConversation({
    required this.nomParcours,
    required this.parcoursSuggere,
    required this.context,
    this.onResultatEnigme,
    super.key,
  });

  final String nomParcours;
  final Parcours? parcoursSuggere;
  final BuildContext context;
  final Function(bool aGagne)? onResultatEnigme;

  @override
  State<FinParcoursConversation> createState() =>
      _FinParcoursConversationState();
}

class _FinParcoursConversationState extends State<FinParcoursConversation> {
  late ConversationCubit conversation;

  // Configuration du Quiz (Scénarisé)
  final String _correctSuspectId = 'orangutan';
  bool _quizResolu = false;
  int _errorCount = 0;
  final int _maxErrors = 3;
  String? _selectedSuspectId;
  final Set<String> _eliminatedSuspectsIds = {};

  final List<String> _indicesImages = [
    'assets/data/images/1a6b5d0dea10a56c25c48ee03e8fb592.png',
    'assets/data/images/01d44737db96e5fa1d898ae3080278d6.jpg',
  ];

  final List<Map<String, dynamic>> suspectsData = [
    {
      'id': 'chimpanzee',
      'name': 'Le Chimpanzé',
      'imagePath': 'assets/data/images/1a6b5d0dea10a56c25c48ee03e8fb592.png',
      'borderColor': Colors.red
    },
    {
      'id': 'orangutan',
      'name': "L'Orang-Outan",
      'imagePath': 'assets/data/images/0b992a24c22a642789d307bc7c3ca705.png',
      'borderColor': Colors.blue
    },
    {
      'id': 'lemur',
      'name': 'Le Lémurien',
      'imagePath': 'assets/data/images/1b78c84a09553a045d21a21cd364d068.jpg',
      'borderColor': Colors.limeAccent
    },
    {
      'id': 'shark',
      'name': 'Le Requin',
      'imagePath': 'assets/data/images/1bc110119cd0189c60e703a5a677f94e.jpg',
      'borderColor': Colors.green
    },
  ];

  @override
  void initState() {
    super.initState();

    final parcoursState = BlocProvider.of<ParcoursCubit>(widget.context).state;
    final bool estScenarise = parcoursState.parcours?.isScenarise ?? false;

    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: estScenarise
          ? _initialiserElementsScenarises()
          : _initialiserElementsClassiques(),
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );
  }

  List<ElementDeConversation> _initialiserElementsClassiques() {
    final List<ElementDeConversation> res = [
      ConversationElementTexteMessage(
        'Félicitations, tu as terminé le parcours **${widget.nomParcours}**',
        temporisation: 0,
      ),
      const ConversationElementTexteMessage(
        "J'espère que tu as apprécié cette visite. Tu peux maintenant retourner à l'accueil pour continuer à explorer le musée.",
        temporisation: 500,
      ),
    ];

    print("parcoursSuggere: ${widget.parcoursSuggere}");

    // C'est cette méthode qui va gérer proprement l'affichage SI ET SEULEMENT SI le parcours existe
    _ajouterSuggestionEtBoutons(res);
    return res;
  }

  // for ParcoursScenarise
  List<ElementDeConversation> _initialiserElementsScenarises() {
    return [
      ConversationElementTexteMessage(
        'Félicitations, tu as atteint la fin du parcours **${widget.nomParcours}** !',
        temporisation: 0,
      ),
      const ConversationElementTexteMessage(
        "Voici nos 4 suspects potentiels, selon toi qui a kidnappé mon meilleur ami Wilson ?",
        temporisation: 500,
      ),
      _buildQuizElement(),
    ];
  }

  void _ajouterSuggestionEtBoutons(List<ElementDeConversation> elements) {
    if (widget.parcoursSuggere != null) {
      elements.addAll(<ElementDeConversation>[
        ConversationElementTexteMessage(
          "Cependant, je te suggère d'aller jeter un œil au parcours **${widget.parcoursSuggere?.titre}**.",
        ),
        ConversationElementTexteMessage(widget.parcoursSuggere!.description),
        const ConversationElementTexteMessage(
            'Voici quelques œuvres que tu pourrais y découvrir :'),
        ConversationElementGallerie(
          widget.parcoursSuggere!.listeOeuvres
              .where((e) => e.oeuvre != null)
              .map((e) => e.oeuvre!.imagePrincipale.nom)
              .toList(),
        ),
      ]);
    }

    elements.add(
      ConversationElementMultiBouton(
        estUnELementBloquant: false,
        _genererBoutonsFinaux(),
      ),
    );
    elements.add(ConversationElementEspacement(hauteur: 20.sp));
  }

  List<BoutonPourConversation> _genererBoutonsFinaux() {
    final List<BoutonPourConversation> boutons = [];

    boutons.add(BoutonPourConversation(
      "Retour à l'accueil",
      () => _quitterVersAccueil(),
      widget.parcoursSuggere == null
          ? AppCouleurs.principale
          : AppCouleurs.gris,
      AppCouleurs.blanc,
    ));

    // Bouton Nouveau Parcours (Si suggestion)
    if (widget.parcoursSuggere != null) {
      boutons.add(BoutonPourConversation(
        'Découvrir le parcours',
        () => _lancerNouveauParcours(),
        AppCouleurs.principale,
        AppCouleurs.blanc,
      ));
    }

    return boutons;
  }

  void _quitterVersAccueil() {
    BlocProvider.of<ParcoursCubit>(widget.context).reinitialiserParcours();
    Navigator.pushNamedAndRemoveUntil(
        widget.context, '/page_accueil', (route) => false);
  }

  void _lancerNouveauParcours() {
    if (widget.parcoursSuggere == null) return;

    final bool prochainEstScenarise =
        widget.parcoursSuggere is ParcoursScenarise;
    final sl = BlocProvider.of<ParcoursCubit>(widget.context);

    sl.reinitialiserParcours();
    sl.lancerParcours(widget.parcoursSuggere!.idUnique,
        getIt<PublicationCubit>().musee!, prochainEstScenarise);

    Navigator.pushNamedAndRemoveUntil(
        widget.context, '/page_oeuvre_conversation', (route) => false);
  }

  // for ParcoursScenarise
  ConversationElementResponsesList _buildQuizElement() {
    return ConversationElementResponsesList(
        suspectsData: suspectsData,
        selectedSuspectId: _selectedSuspectId,
        eliminatedSuspectsIds: _eliminatedSuspectsIds,
        temporisation: 0,
        estUnELementBloquant: true,
        onSuspectSelected: (suspectId) {
          if (_quizResolu) return;

          setState(() {
            if (suspectId != _correctSuspectId &&
                !_eliminatedSuspectsIds.contains(suspectId)) {
              _eliminatedSuspectsIds.add(suspectId);
              _errorCount++;

              if (_errorCount <= 2) {
                conversation.supprimerDernierMessage();
                conversation.ajouterElements([
                  ConversationElementTexteMessage(
                      "Tu t'es trompé(e), voici l'indice n°$_errorCount !"),
                  ConversationElementIndiceImageMessage(
                      _indicesImages[_errorCount - 1],
                      auteur: "Wilson"),
                  _buildQuizElement()
                ]);
                return;
              }

              if (_errorCount >= _maxErrors) {
                _quizResolu = true;
                _finirScenarise(false);
                return;
              }
            } else if (suspectId == _correctSuspectId) {
              _quizResolu = true;
              _finirScenarise(true);
            }
          });
        });
  }

  void _finirScenarise(bool aGagne) {
    final List<ElementDeConversation> suite = [];
    if (aGagne) {
      suite.add(const ConversationElementTexteMessage(
          "Bien joué ! Tu as trouvé le coupable !"));
    } else {
      suite.add(const ConversationElementTexteMessage(
          "Dommage... L'orang-outan était le coupable."));
    }

    _ajouterSuggestionEtBoutons(suite);
    conversation.ajouterElements(suite);
    if (widget.onResultatEnigme != null) widget.onResultatEnigme!(aGagne);
  }

  @override
  Widget build(final BuildContext context) => Container(
        padding: EdgeInsets.only(top: AppEspacements.moyenGrand),
        child: Conversation(
          conversationCubit: conversation,
          scrollable: true,
        ),
      );
}
