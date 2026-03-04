import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/indice/indice_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_quitter_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/info_parcours_en_cours.dart';
import 'package:visite_musee/presentation/widgets/organismes/popup_quiz.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_liste_indice_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../domain/models/dialogue.dart';
import '../../domain/models/response.dart';
import '../cubit/conversation/conversation_state.dart';
import '../cubit/indice/indice_state.dart';
import '../widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';

class PageQuizConversation extends StatefulWidget {
  const PageQuizConversation({
    required this.musee,
    super.key,
  });

  final Musee musee;

  @override
  State<PageQuizConversation> createState() => _PageQuizConversationState();
}

class _PageQuizConversationState extends State<PageQuizConversation> {
  late ConversationCubit conversationCubit;
  bool _isLoading = true;

  bool _interactionBloquee = false;

  @override
  void initState() {
    super.initState();
    // 1. Initialisation du Cubit
    conversationCubit = ConversationCubit(
      elementsAAfficher: [],
      theme: ConversationTheme.SOMBRE,
      avatarParDefaut: widget.musee.urlAvatar ?? '',
    );

    // 2. Chargement du Quiz
    _initialiserContenuQuiz();
  }

  bool _isInitialized = false; // 👈 Ajoute ceci en haut de ton State

  bool _quizTermine = false;

  Future<void> _initialiserContenuQuiz() async {
    // 1. Sécurité indispensable pour éviter les doublons lors des reconstructions
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      // 2. Chargement des données JSON
      final String contenu = await rootBundle.loadString(
          'assets/data/parcours-scenarises/parcours_dialogues.json');
      final Map<String, dynamic> data = json.decode(contenu);

      // 3. Récupération de l'œuvre via le ParcoursCubit
      final stateParcours = context.read<ParcoursCubit>().state;

      if (stateParcours is ParcoursEnCoursState) {
        final String idOeuvre = stateParcours
            .parcours.listeOeuvres[stateParcours.oeuvreActuelle].oeuvre!.id
            .toString();
        final scenarioData = data['dialogues_par_oeuvre'][idOeuvre];

        if (scenarioData != null) {
          final scenario = ScenarioDialogue.fromJson(scenarioData);

          if (mounted) {
            setState(() => _isLoading = false);
          }
          // --- PRÉPARATION DE LA LISTE (TOUT D'UN COUP) ---
          final List<ElementDeConversation> nouveauxElements = [];

          // 4. On ajoute les messages d'introduction depuis le JSON
          for (var msg in scenario.messagesIntroduction) {
            nouveauxElements.add(
              ConversationElementTexteMessage(msg, temporisation: 500),
            );
          }
          // 5. On ajoute la question du quiz
          nouveauxElements.add(
            ConversationElementTexteMessage(
              scenario.quiz.question,
              temporisation: 500,
            ),
          );

          // 6. On ajoute le widget de quiz interactif
          //nouveauxElements.add(_buildQuizElement(scenario.quiz));
          nouveauxElements.add(ConversationElementBouton(
            "Commencer le quiz",
            Colors.pink,
            Colors.white,
            () {
              conversationCubit.demanderOuvertureQuiz(scenario.quiz);
            },
          ));

          // --- ENVOI AU CUBIT ---
          // Cette méthode vide la conversation et lance la nouvelle séquence
          conversationCubit.ajouterElements(nouveauxElements);
        } else {
          _terminerLeQuiz();
        }
      }
    } catch (e) {
      if (mounted) _terminerLeQuiz();
    }
  }

  void _allerALaSuite() {
    _interactionBloquee = false;
    final parcoursCubit = context.read<ParcoursCubit>();
    parcoursCubit.allerOeuvreSuivante();
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/page_oeuvre_conversation',
      (route) => false,
    );
  }

  void _afficherBoutonContinuer() {
    if (mounted) {
      conversationCubit.ajouterElement(
        ConversationElementBouton(
            "Appuie pour continuer", Colors.pink, Colors.white, _allerALaSuite),
      );
    }
  }

  void _terminerLeQuiz() {
    // Logique pour passer à la suite du parcours via le ParcoursCubit
    final state = context.read<ParcoursCubit>().state;
    if (state is ParcoursEnCoursState) {
      // Vous appelez ici votre navigation vers l'étape suivante
      Navigator.pushNamedAndRemoveUntil(
          context, '/page_oeuvre_conversation', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, parcoursState) {
        if (parcoursState is! ParcoursEnCoursState)
          return const SizedBox.shrink();

        return Scaffold(
            // ✅ On utilise la couleur de fond de ton thème (sombre)
            backgroundColor: AppCouleurs.noir,
            body: SafeArea(
              child: Column(children: [
                // 1. HEADER (L'en-tête arrondi avec le titre et le bouton quitter)
                Padding(
                  padding: EdgeInsets.all(AppEspacements.normal),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: AppEspacements.normal,
                        vertical: AppEspacements.petit),
                    decoration: BoxDecoration(
                      color: AppCouleurs.gris, // Couleur de fond du header
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: InfoParcoursEnCours(
                            nomParcours: parcoursState.parcours.titre,
                            couleurTexte: AppCouleurs.blanc,
                          ),
                        ),
                        const BoutonQuitterParcours(),
                      ],
                    ),
                  ),
                ),

                // 2. CORPS DE LA CONVERSATION QUIZ
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppCouleurs.noir))
                      : BlocProvider.value(
                          value: conversationCubit,
                          child: MultiBlocListener(
                            listeners: [
                              BlocListener<IndiceCubit, IndiceState>(
                                  listener: (context, state) {
                                debugPrint(
                                    '🟣 BlocListener triggered: ${state.lastEvent}');

                                if (state.lastEvent == IndiceEvent.victoire) {
                                  conversationCubit.ajouterElement(
                                      ConversationElementListeIndicesMessage(
                                    indices: state.listeIndices,
                                  ));
                                }
                              }),
                              BlocListener<ConversationCubit,
                                      ConversationState>(
                                  listenWhen: (previous, current) =>
                                      previous.quizAouvrir !=
                                      current.quizAouvrir,
                                  listener: (context, state) async {
                                    if (state.quizAouvrir != null) {
                                      final quiz = state.quizAouvrir!;

                                      final reponse = await showDialog<Reponse>(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (_) => PopupQuiz(
                                          titre: "Quiz du parcours",
                                          question: quiz.question,
                                          reponses: quiz.reponses,
                                        ),
                                      );

                                      if (reponse != null) {
                                        final cubit =
                                            context.read<ConversationCubit>();

                                        cubit.quizTraite(
                                          quiz: quiz,
                                          reponse: reponse,
                                        );

                                        // ✅ Supprime le bouton "Commencer le quiz"
                                        cubit.supprimerDernierMessage();

                                        // ✅ Ajoute bouton continuer
                                        _afficherBoutonContinuer();
                                      }
                                    }
                                  })
                            ],
                            child: Conversation(
                              conversationCubit: conversationCubit,
                              scrollable:
                                  true, // Pour pouvoir scroller si le quiz est long
                              interactionEnabled: !_interactionBloquee,
                            ),
                          ),
                        ),
                ),
              ]),
            ));
      },
    );
  }
}
