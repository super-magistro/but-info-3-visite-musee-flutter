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
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_reponses.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../cubit/indice/indice_cubit.dart';
import '../../cubit/indice/indice_state.dart';
import '../templates/conversation/text_message/element_indice_message.dart';
import '../templates/conversation/text_message/element_liste_indice_message.dart';

class FinParcoursConversation extends StatefulWidget {
  const FinParcoursConversation({
    required this.nomParcours,
    required this.parcoursSuggere,
    required this.context,
    this.onResultatEnigme, // Nouveau callback
    super.key,
  });

  final String nomParcours;
  final Parcours? parcoursSuggere;
  final BuildContext context;
  final Function(bool aGagne)? onResultatEnigme;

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
  late IndiceState indiceState;
  bool _initialized = false;

  final List<String> _indicesImages = [
    'assets/data/images/1a6b5d0dea10a56c25c48ee03e8fb592.png', // Image pour la 1ère erreur
    'assets/data/images/01d44737db96e5fa1d898ae3080278d6.jpg', // Image pour la 2ème erreur
  ];

  String? _selectedSuspectId;
  Set<String> _eliminatedSuspectsIds = {};

  // NOUVELLES VARIABLES D'ÉTAT
  final String _correctSuspectId = 'orangutan';
  bool _quizResolu = false;

  int _errorCount = 0;
  final int _maxErrors =
      3; // Drapeau pour s'assurer que la suite n'est ajoutée qu'une fois

  final List<Map<String, dynamic>> suspectsData = [
    {
      'id': 'chimpanzee',
      'name': 'Le Chimpanzé',
      'imagePath': 'assets/data/images/1a6b5d0dea10a56c25c48ee03e8fb592.png',
      'borderColor': Colors.red,
    },
    {
      'id': 'orangutan',
      'name': "L'Orang-Outan",
      'imagePath': 'assets/data/images/0b992a24c22a642789d307bc7c3ca705.png',
      'borderColor': Colors.blue,
    },
    {
      'id': 'lemur',
      'name': 'Le Lémurien',
      'imagePath': 'assets/data/images/1b78c84a09553a045d21a21cd364d068.jpg',
      'borderColor': Colors.limeAccent,
    },
    {
      'id': 'shark',
      'name': 'Le Requin',
      'imagePath': 'assets/data/images/1bc110119cd0189c60e703a5a677f94e.jpg',
      'borderColor': Colors.green,
    },
  ];

  void _ajouterElementsDefaite() {
    final List<ElementDeConversation> elementsDeDefaite = [];

    // Message de défaite
    elementsDeDefaite.add(
      const ConversationElementTexteMessage(
        "Oups ! Tu as épuisé tes 3 tentatives. L'orang-outan était le coupable. Pas de panique, l'important est de continuer l'aventure !",
      ),
    );

    // Message de fin de parcours (Texte original que vous aviez)
    elementsDeDefaite.add(
      const ConversationElementTexteMessage(
        "Même sans avoir trouvé le coupable, le parcours est terminé. J'espère que tu as apprécié cette visite.",
      ),
    );

    // Ajoutez la suggestion de parcours et les boutons (logique réutilisée)
    _ajouterSuggestionEtBoutons(elementsDeDefaite);

    // 🚨 Débloque et relance la conversation
    conversation.ajouterElements(elementsDeDefaite);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (widget.onResultatEnigme != null) {
        // On force l'état à false pour afficher la Zarafa triste
        widget.onResultatEnigme!(false);
      }
    });
  }

  // 🚨 1. MÉTHODE POUR AJOUTER LA SUITE DE LA CONVERSATION
  void _ajouterElementsFinaux() {
    final List<ElementDeConversation> elementsDeVictoire = [];

    // Message de confirmation/félicitations pour l'énigme (VICTOIRE)
    elementsDeVictoire.add(
      const ConversationElementTexteMessage(
        "Absolument ! L'orang-outan est notre coupable. Bien joué ! Tu as résolu l'énigme !",
      ),
    );

    if (widget.onResultatEnigme != null) {
      widget.onResultatEnigme!(true);
    }

    _ajouterSuggestionEtBoutons(elementsDeVictoire);

    // Débloque et relance la conversation
    conversation.ajouterElements(elementsDeVictoire);
  }

  void _ajouterSuggestionEtBoutons(List<ElementDeConversation> elements) {
    if (widget.parcoursSuggere != null) {
      elements.addAll(<ElementDeConversation>[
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

    elements
      ..add(
        ConversationElementMultiBouton(
          estUnELementBloquant: false,
          widget.boutonPourConversation(
            parcoursSuggere: widget.parcoursSuggere,
          ),
        ),
      )
      ..add(ConversationElementEspacement(hauteur: 20.sp));
  }

  /* Conversation set up that is called multiple times */
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    indiceState = context.read<IndiceCubit>().state;

    final elementsAAfficher = <ElementDeConversation>[
      ConversationElementTexteMessage(
        'Félicitations, tu as atteint la fin du parcours **${widget.nomParcours} !',
        temporisation: 0,
      ),
      ConversationElementListeIndicesMessage(
        indices: indiceState.listeIndices,
        ConvFinale: true,
      ),
      ConversationElementTexteMessage(
        "Voici nos 4 suspects potentiels, selon toi qui a kidnappé mon meilleur ami Wilson ?",
        temporisation: 500,
      ),
      _buildQuizElement(),
    ];

    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: elementsAAfficher,
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );
  }

  @override
  void initState() {
    super.initState();
    debugPrint('❌ Error  fin Parcours');
  }

  ConversationElementResponsesList _buildQuizElement() {
    return ConversationElementResponsesList(
        suspectsData: suspectsData,
        selectedSuspectId: _selectedSuspectId,
        eliminatedSuspectsIds: _eliminatedSuspectsIds,
        temporisation: 0,
        estUnELementBloquant: true,
        onSuspectSelected: (suspectId) {
          // 1. Sécurité : on ne fait rien si le quiz est déjà fini
          if (_quizResolu) return;

          setState(() {
            // 2. Gestion de la sélection visuelle (bordure jaune)
            if (_selectedSuspectId == suspectId) {
              _selectedSuspectId = null;
            } else {
              _selectedSuspectId = suspectId;
            }

            // 3. LOGIQUE D'ERREUR (Le suspect n'est pas l'orang-outan)
            if (suspectId != _correctSuspectId &&
                !_eliminatedSuspectsIds.contains(suspectId)) {
              _eliminatedSuspectsIds.add(suspectId);
              _selectedSuspectId = null;
              _errorCount++;

              // --- ENVOI D'UN INDICE (Tentative 1 et 2) ---
              if (_errorCount <= 2) {
                // 🚨 CRUCIAL : On supprime la grille actuelle qui bloque le Cubit
                conversation.supprimerDernierMessage();

                // On déclare l'indice en utilisant votre classe existante
                final elementIndice = ConversationElementIndiceImageMessage(
                  _indicesImages[_errorCount -
                      1], // Chemin de l'image (vérifiez bien l'extension .jpg/.png)
                  imageDeBase: _indicesImages[_errorCount - 1],
                  auteur: "Wilson",
                  legende: "Indice n°$_errorCount : Regarde bien ce détail...",
                  temporisation: 500,
                  estUnELementBloquant:
                      false, // L'image ne doit pas bloquer la suite
                );

                final elementIndiceText = ConversationElementTexteMessage(
                  "Tu t'es trompé(e) mais ce n'est pas grave car j'ai l'indice n°$_errorCount ! pour toi !",
                  temporisation: 500,
                );

                // 🚨 REDÉMARRAGE : On injecte l'indice PUIS la nouvelle grille
                // La nouvelle grille (via _buildQuizElement) rebloquera le Cubit après l'image.
                conversation.ajouterElements(
                    [elementIndiceText, elementIndice, _buildQuizElement()]);

                return; // On sort pour éviter de rafraîchir deux fois
              }

              // --- DÉFAITE (Tentative 3) ---
              if (_errorCount >= _maxErrors) {
                _quizResolu = true;
                _ajouterElementsDefaite();
                return;
              }
            }

            // 4. LOGIQUE DE VICTOIRE (L'orang-outan est trouvé)
            else if (suspectId == _correctSuspectId) {
              _quizResolu = true;
              _selectedSuspectId = suspectId;
              _ajouterElementsFinaux();
              return;
            }

            // 5. RAFRAÎCHISSEMENT SIMPLE (Si clic sur un déjà éliminé ou désélection)
            if (!_quizResolu) {
              conversation.remplacerDernierMessage(_buildQuizElement());
            }
          });
        });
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
