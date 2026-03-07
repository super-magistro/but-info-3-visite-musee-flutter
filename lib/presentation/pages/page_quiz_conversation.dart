import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/quizz.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/indice/indice_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_quitter_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/info_parcours_en_cours.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_liste_indice_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_quiz_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../domain/models/dialogue.dart';
import '../../domain/models/parcours.dart';
import '../../domain/models/parcours_scenarise.dart';
import '../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../../routes/app_router.dart';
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
  List<int> _indicesCliques = [];
  int _errorCount = 0;
  bool _quizResolving = false;
  bool _interactionBloquee = false;

  @override
  void initState() {
    print("PAGE QUIZ");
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

  /* ça va ptt regler mes problèmes */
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
          nouveauxElements.add(_buildQuizElement(scenario.quiz));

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

  ConversationElementQuiz _buildQuizElement(Quiz quiz) {
    return ConversationElementQuiz(
      quiz: quiz,
      indicesErreurs: _indicesCliques,
      onAction: (reponse, index) async { // Passé en async pour mieux gérer le flux
        if (_quizResolving) return;
        _quizResolving = true;

        setState(() {
          _interactionBloquee = true;
        });

        // 1. On retire le quiz pour laisser place à la réponse
        conversationCubit.supprimerDernierMessage();

        if (reponse.bonneReponse) {
          // --- VICTOIRE ---
          setState(() {
            _indicesCliques.add(index);
            _quizTermine = true; // Marquer le quiz comme fini
          });

          // 2. Afficher le message de succès immédiatement
          conversationCubit.ajouterElement(
            ConversationElementTexteMessage(
              "Bravo ! La bonne réponse était effectivement : ${reponse.titre}",
              temporisation: 0,
            ),
          );

          // 3. Déclencher la victoire de l'indice dans le BLoC
          // Le BlocListener dans build s'occupera d'ajouter le widget de l'indice
          context.read<IndiceCubit>().IndiceVictory();

          // 4. Attendre un peu avant d'afficher le bouton final
          // On augmente un peu le délai pour laisser l'utilisateur voir l'indice
          await Future.delayed(const Duration(seconds: 4));

          if (mounted) {
            conversationCubit.ajouterElement(
              ConversationElementBouton(
                  "Appuie pour continuer",
                  Colors.pink,
                  Colors.white,
                      () => _allerALaSuite()
              ),
            );
          }
        } else {
          // --- ERREUR ---
          setState(() {
            _errorCount++;
            _indicesCliques.add(index);
          });

          if (_errorCount >= 2) {
            conversationCubit.ajouterElement(
              ConversationElementTexteMessage(
                "Dommage ! La réponse était : ${quiz.reponses.firstWhere((e) => e.bonneReponse).titre}",
              ),
            );

            await Future.delayed(const Duration(seconds: 3));
            _afficherBoutonContinuer();
          } else {
            conversationCubit.ajouterElement(
              const ConversationElementTexteMessage(
                "Ce n'est pas ça... Il te reste une chance !",
                temporisation: 500,
              ),
            );

            // On ré-affiche le quiz avec les nouveaux boutons grisés
            conversationCubit.ajouterElement(_buildQuizElement(quiz));

            setState(() {
              _quizResolving = false;
              _interactionBloquee = false;
            });
          }
        }
      },
    );
  }

  Future<void> _allerALaSuite() async {
    _interactionBloquee = false;
    final parcoursCubit = context.read<ParcoursCubit>();
    parcoursCubit.allerOeuvreSuivante();
    parcoursCubit.reinitialiserAucuneAnecdoteLue();
    await Navigator
        .pushNamed(
      context,
      '/page_oeuvre_conversation',
      arguments: PageDetailParcoursArguments(
        context
            .read<ParcoursCubit>()
            .state
            .parcours!
            .isScenarise
            ? InfosCarteParcours.fromScenarise(context
            .read<ParcoursCubit>()
            .state
            .parcours! as ParcoursScenarise)
            : InfosCarteParcours.fromParcours(context
            .read<ParcoursCubit>()
            .state
            .parcours! as Parcours),
        false,
        context
            .read<ParcoursCubit>()
            .state
            .parcours!
            .isScenarise,
      ),
    );
  }

  void _afficherBoutonContinuer() {
    if (mounted) {
      conversationCubit.ajouterElement(
        ConversationElementBouton(
            "Appuie pour continuer",
            Colors.pink,
            Colors.white,
            _allerALaSuite
        ),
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
            child: Column(
              children: [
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
                      : BlocListener<IndiceCubit, IndiceState>(
                          listener: (context, state) {
                            debugPrint(
                                '🟣 BlocListener triggered: ${state.lastEvent}');

                            if (state.lastEvent == IndiceEvent.victoire) {
                              conversationCubit.ajouterElement(
                                  ConversationElementListeIndicesMessage(
                                indices: state.listeIndices,
                              ));
                            }
                          },
                          child: Conversation(
                            conversationCubit: conversationCubit,
                            scrollable:
                                true, // Pour pouvoir scroller si le quiz est long
                            interactionEnabled: !_interactionBloquee,
                          ),
                        ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
