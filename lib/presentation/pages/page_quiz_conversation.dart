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
import 'package:visite_musee/presentation/widgets/organismes/overlay_recompense.dart';
import 'package:visite_musee/presentation/widgets/organismes/popup_quiz.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_liste_indice_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../domain/models/dialogue.dart';
import '../../domain/models/parcours.dart';
import '../../domain/models/parcours_scenarise.dart';
import '../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../../routes/app_router.dart';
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

  bool _afficherOverlay = false;
  String _cheminImageFinale = "";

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
          if (mounted) setState(() => _isLoading = false);

          // --- PRÉPARATION DE LA LISTE (TOUT D'UN COUP) ---
          final List<ElementDeConversation> nouveauxElements = [];

          for (var msg in scenario.messagesIntroduction) {
            nouveauxElements
                .add(ConversationElementTexteMessage(msg, temporisation: 1000));
          }
          nouveauxElements.add(ConversationElementTexteMessage(
              scenario.quiz.question,
              temporisation: 1000));
          //nouveauxElements.add(_buildQuizElement(scenario.quiz));

          // 6. On ajoute le widget de quiz interactif
          nouveauxElements.add(ConversationElementBouton(
            "Commencer le quiz",
            AppCouleurs.principale,
            Colors.white,
            () {
              conversationCubit.demanderOuvertureQuiz(scenario.quiz);
            },
          ));

          // --- ENVOI AU CUBIT ---
          // Cette méthode vide la conversation et lance la nouvelle séquence
          conversationCubit.ajouterElements(nouveauxElements);
        } else {
          _terminerLeQuizSansTransition();
        }
      }
    } catch (e) {
      if (mounted) _terminerLeQuizSansTransition();
    }
  }

  Future<void> _onFermetureOverlay() async {
    setState(() {
      _afficherOverlay = false;
      _interactionBloquee = false;
    });
    await Future.delayed(const Duration(milliseconds: 300));
    await _allerALaSuite();
  }

  Future<void> _allerALaSuite() async {
    _interactionBloquee = false;
    final parcoursCubit = context.read<ParcoursCubit>();

    if (parcoursCubit.state.parcours == null) return;

    parcoursCubit.allerOeuvreSuivante();
    parcoursCubit.reinitialiserAucuneAnecdoteLue();

    final parcours = parcoursCubit.state.parcours!;
    final infosCarte = parcours.isScenarise
        ? InfosCarteParcours.fromScenarise(parcours as ParcoursScenarise)
        : InfosCarteParcours.fromParcours(parcours as Parcours);

    await Navigator.pushNamed(
      context,
      '/page_oeuvre_conversation',
      arguments: PageDetailParcoursArguments(
        infosCarte,
        false,
        parcours.isScenarise,
      ),
    );
  }

  void _afficherBoutonContinuer() {
    if (mounted) {
      conversationCubit.ajouterElements([
        ConversationElementTexteMessage(
            "Donnes tout pout décourvir un indice à l'étape suivante!!"),
        ConversationElementBouton("Appuie pour continuer",
            AppCouleurs.principale, Colors.white, _allerALaSuite),
      ]);
    }
  }

  void _terminerLeQuizSansTransition() {
    final parcoursCubit = context.read<ParcoursCubit>();
    parcoursCubit.allerOeuvreSuivante();
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/page_oeuvre_conversation',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, parcoursState) {
        if (parcoursState is! ParcoursEnCoursState)
          return const SizedBox.shrink();

        return OverlayRecompense(
            estVisible: _afficherOverlay,
            cheminIndice: _cheminImageFinale,
            onFermer: _onFermetureOverlay,
            child: Scaffold(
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

                                    if (state.lastEvent ==
                                        IndiceEvent.victoire) {
                                      conversationCubit.ajouterElement(
                                          ConversationElementListeIndicesMessage(
                                        indices: state.listeIndices,
                                      ));
                                      _afficherBoutonContinuer();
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

                                          final bool? QuizReussi =
                                              await showDialog<bool>(
                                            context: context,
                                            barrierDismissible: false,
                                            builder: (_) => PopupQuiz(
                                              titre: "Quiz du parcours",
                                              question: quiz.question,
                                              reponses: quiz.reponses,
                                            ),
                                          );

                                          if (QuizReussi == true) {
                                            final cubit = context
                                                .read<ConversationCubit>();
                                            cubit.nettoyerConversation();

                                            final stateIndice = context
                                                .read<IndiceCubit>()
                                                .state;

                                            String cheminIndice = "";
                                            if (stateIndice
                                                    .dernierIndiceDecouvert !=
                                                null) {
                                              cheminIndice = stateIndice
                                                  .dernierIndiceDecouvert!
                                                  .value;
                                            } else if (stateIndice
                                                .listeIndices.isNotEmpty) {
                                              cheminIndice = stateIndice
                                                  .listeIndices.keys.last.value;
                                            }

                                            // 3️⃣ Affiche l'overlay
                                            if (mounted) {
                                              setState(() {
                                                _cheminImageFinale =
                                                    cheminIndice;
                                                _afficherOverlay = true;
                                              });
                                            }
                                          } else if (QuizReussi != null) {
                                            final cubit = context
                                                .read<ConversationCubit>();
                                            /* Supprime le bouton "Commencer le quiz"*/
                                            cubit.nettoyerConversation();

                                            final stateIndice = context
                                                .read<IndiceCubit>()
                                                .state;
                                            cubit.ajouterElement(
                                              ConversationElementListeIndicesMessage(
                                                indices:
                                                    stateIndice.listeIndices,
                                              ),
                                            );
                                            _afficherBoutonContinuer();
                                          }
                                        }
                                      })
                                ],
                                child: Conversation(
                                  conversationCubit: conversationCubit,
                                  scrollable: true,
                                  /* Pour pouvoir scroller si le quiz est long*/
                                  interactionEnabled: !_interactionBloquee,
                                ),
                              ),
                            ),
                    ),
                  ]),
                )));
      },
    );
  }
}
