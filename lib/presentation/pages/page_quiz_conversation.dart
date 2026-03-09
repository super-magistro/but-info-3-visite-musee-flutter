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
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_quiz_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_liste_indice_message.dart';
import 'package:visite_musee/presentation/widgets/organismes/overlay_recompense.dart';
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
  bool _isInitialized = false;

  final List<int> _indicesCliques = [];
  int _errorCount = 0;
  bool _quizResolving = false;
  bool _interactionBloquee = false;

  // --- VARIABLES POUR L'OVERLAY ---
  bool _afficherOverlay = false;
  String _cheminImageFinale = "";

  @override
  void initState() {
    super.initState();
    conversationCubit = ConversationCubit(
      elementsAAfficher: [],
      theme: ConversationTheme.SOMBRE,
      avatarParDefaut: widget.musee.urlAvatar,
    );
    _initialiserContenuQuiz();
  }

  Future<void> _initialiserContenuQuiz() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      final String contenu = await rootBundle.loadString(
          'assets/data/parcours-scenarises/parcours_dialogues.json');
      final Map<String, dynamic> data = json.decode(contenu);
      final stateParcours = context.read<ParcoursCubit>().state;

      if (stateParcours is ParcoursEnCoursState) {
        final String idOeuvre = stateParcours
            .parcours.listeOeuvres[stateParcours.oeuvreActuelle].oeuvre!.id
            .toString();
        final scenarioData = data['dialogues_par_oeuvre'][idOeuvre];

        if (scenarioData != null) {
          final scenario = ScenarioDialogue.fromJson(scenarioData);
          if (mounted) setState(() => _isLoading = false);

          final List<ElementDeConversation> nouveauxElements = [];
          for (var msg in scenario.messagesIntroduction) {
            nouveauxElements.add(ConversationElementTexteMessage(msg, temporisation: 1000));
          }
          nouveauxElements.add(ConversationElementTexteMessage(scenario.quiz.question, temporisation: 1000));
          nouveauxElements.add(_buildQuizElement(scenario.quiz));
          conversationCubit.ajouterElements(nouveauxElements);
        } else {
          _terminerLeQuizSansTransition();
        }
      }
    } catch (e) {
      if (mounted) _terminerLeQuizSansTransition();
    }
  }

  ConversationElementQuiz _buildQuizElement(Quiz quiz) {
    return ConversationElementQuiz(
      quiz: quiz,
      indicesErreurs: _indicesCliques,
      onAction: (reponse, index) async {
        if (_quizResolving) return;
        _quizResolving = true;

        // On bloque les interactions au début de l'action
        setState(() => _interactionBloquee = true);

        conversationCubit.supprimerDernierMessage();

        if (reponse.bonneReponse) {
          // --- VICTOIRE ---
          setState(() {
            _indicesCliques.add(index);
          });

          context.read<IndiceCubit>().IndiceVictory();

          conversationCubit.ajouterElement(
            ConversationElementTexteMessage(
              "Bravo ! La bonne réponse était effectivement : ${reponse.titre}",
              temporisation: 0,
            ),
          );

          // Affichage de la liste des indices dans le chat
          final stateIndice = context.read<IndiceCubit>().state;
          conversationCubit.ajouterElement(
              ConversationElementListeIndicesMessage(indices: stateIndice.listeIndices)
          );

          // Récupération de l'image pour l'overlay
          String cheminIndice = "";
          if (stateIndice.dernierIndiceDecouvert != null) {
            cheminIndice = stateIndice.dernierIndiceDecouvert!.value;
          } else if (stateIndice.listeIndices.isNotEmpty) {
            cheminIndice = stateIndice.listeIndices.keys.last.value;
          }

          await Future.delayed(const Duration(milliseconds: 1500));
          if (mounted) {
            setState(() {
              _cheminImageFinale = cheminIndice;
              _afficherOverlay = true;
              // Note : _interactionBloquee reste à true tant que l'overlay est ouvert
            });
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

            if (mounted) {
              setState(() {
                _interactionBloquee = false;
                _quizResolving = false;
              });
              _afficherBoutonContinuer();
            }
          } else {
            // Erreur simple, on recommence
            conversationCubit.ajouterElement(
              const ConversationElementTexteMessage(
                "Ce n'est pas ça... Il te reste une chance !",
                temporisation: 500,
              ),
            );
            conversationCubit.ajouterElement(_buildQuizElement(quiz));

            // On débloque pour le nouvel essai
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

  void _terminerLeQuizSansTransition() {
    context.read<ParcoursCubit>().allerOeuvreSuivante();
    Navigator.pushNamedAndRemoveUntil(context, '/page_oeuvre_conversation', (route) => false);
  }

  // Ancien code conservé au cas où, mais remplacé par _terminerLeQuizSansTransition
  void _terminerLeQuiz() {
    final state = context.read<ParcoursCubit>().state;
    if (state is ParcoursEnCoursState) {
      Navigator.pushNamedAndRemoveUntil(
          context, '/page_oeuvre_conversation', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, parcoursState) {
        if (parcoursState is! ParcoursEnCoursState) return const SizedBox.shrink();

        // Utilisation de l'OverlayRecompense qui enveloppe le Scaffold
        return OverlayRecompense(
          estVisible: _afficherOverlay,
          cheminIndice: _cheminImageFinale,
          onFermer: _onFermetureOverlay, // Appelé quand on ferme le cadeau

          child: Scaffold(
            backgroundColor: AppCouleurs.noir,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(AppEspacements.normal),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: AppEspacements.normal, vertical: AppEspacements.petit),
                      decoration: BoxDecoration(color: AppCouleurs.gris, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: InfoParcoursEnCours(nomParcours: parcoursState.parcours.titre, couleurTexte: AppCouleurs.blanc)),
                          const BoutonQuitterParcours(),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator(color: AppCouleurs.noir))
                        : Conversation(
                      conversationCubit: conversationCubit,
                      scrollable: true,
                      interactionEnabled: !_interactionBloquee,
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}