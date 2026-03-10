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
  bool _isInitialized = false;

  final GlobalKey exitKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    conversationCubit = ConversationCubit(
      elementsAAfficher: [],
      theme: ConversationTheme.SOMBRE,
      avatarParDefaut: widget.musee.urlAvatar ?? '',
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

          if (mounted) {
            setState(() => _isLoading = false);
          }
          final List<ElementDeConversation> nouveauxElements = [];

          for (var msg in scenario.messagesIntroduction) {
            nouveauxElements.add(
              ConversationElementTexteMessage(msg, temporisation: 500),
            );
          }

          nouveauxElements.add(ConversationElementBouton(
            "Commencer le quiz",
            AppCouleurs.principale,
            Colors.white,
                () {
              conversationCubit.demanderOuvertureQuiz(scenario.quiz);
            },
          ));

          conversationCubit.ajouterElements(nouveauxElements);
        } else {
          _allerALaSuite();
        }
      }
    } catch (e) {
      if (mounted) _allerALaSuite();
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
      conversationCubit.ajouterElements([
        ConversationElementTexteMessage("Tu as fini le quiz de cette étape!"),
        ConversationElementTexteMessage(
            "Tu peux maintenant continuer l'enquête et passer à l'oeuvre suivante."),
        ConversationElementBouton("Appuie pour continuer",
            AppCouleurs.principale, Colors.white, _allerALaSuite),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, parcoursState) {
        if (parcoursState is! ParcoursEnCoursState) {
          return const SizedBox.shrink();
        }

        return Scaffold(
            backgroundColor: AppCouleurs.noir,
            body: SafeArea(
              child: Column(children: [
                Padding(
                  padding: EdgeInsets.all(AppEspacements.normal),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: AppEspacements.normal,
                        vertical: AppEspacements.petit),
                    decoration: BoxDecoration(
                      color: AppCouleurs.gris,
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
                        BoutonQuitterParcours(key: exitKey),
                      ],
                    ),
                  ),
                ),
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

                                final bool? QuizReussi = await showGeneralDialog<bool>(
                                  context: context,
                                  barrierDismissible: false,
                                  barrierColor: Colors.black.withOpacity(0.7),
                                  transitionDuration: const Duration(milliseconds: 400),
                                  pageBuilder: (context, animation, secondaryAnimation) {
                                    return PopupQuiz(
                                      titre: "Quiz du parcours",
                                      question: quiz.question,
                                      reponses: quiz.reponses,
                                    );
                                  },
                                  transitionBuilder: (context, animation, secondaryAnimation, child) {
                                    return FadeTransition(
                                      opacity: CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOut,
                                      ),
                                      child: child,
                                    );
                                  },
                                );

                                if (QuizReussi != null) {
                                  final cubit =
                                  context.read<ConversationCubit>();
                                  cubit.nettoyerConversation();
                                  _afficherBoutonContinuer();
                                }
                              }
                            })
                      ],
                      child: Conversation(
                        conversationCubit: conversationCubit,
                        scrollable: true,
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