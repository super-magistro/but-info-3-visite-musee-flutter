import 'package:flutter/material.dart';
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

import '../../domain/models/parcours.dart';
import '../../domain/models/parcours_scenarise.dart';
import '../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../../routes/app_router.dart';
import '../cubit/conversation/conversation_state.dart';
import '../cubit/indice/indice_state.dart';
import '../cubit/parcoursScenarise/parcoursScenarise_cubit.dart';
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

  bool _afficherOverlay = false;
  String _cheminImageFinale = "";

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

  // 🚨 FIX 1 : On ne navigue plus automatiquement à la suite à la fermeture !
  // Cela permet à l'utilisateur de voir son nouvel indice dans la conversation
  // et d'appuyer lui-même sur "Continuer".
  void _onFermetureOverlay() {
    setState(() {
      _afficherOverlay = false;
      _interactionBloquee = false;
    });
  }

  Future<void> _initialiserContenuQuiz() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      final stateParcours = context.read<ParcoursCubit>().state;
      final questionsParcours = context.read<ParcoursScenariseCubit>().state;

      if (stateParcours is ParcoursEnCoursState) {
        final String idOeuvre = stateParcours
            .parcours.listeOeuvres[stateParcours.oeuvreActuelle].oeuvre!.id
            .toString();
        final scenario =
        questionsParcours.contenuParcours?.dialoguesParOeuvre[idOeuvre];
        if (scenario != null) {
          if (mounted) setState(() => _isLoading = false);

          final List<ElementDeConversation> nouveauxElements = [];

          for (var msg in scenario.messagesIntroduction) {
            nouveauxElements
                .add(ConversationElementTexteMessage(msg, temporisation: 1000));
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
          _terminerLeQuizSansTransition();
        }
      }
    } catch (e) {
      if (mounted) _terminerLeQuizSansTransition();
    }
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
            "Donnes tout pout découvrir un indice à l'étape suivante!!"),
        ConversationElementBouton("Appuie pour continuer",
            AppCouleurs.principale, Colors.white, _allerALaSuite),
      ]);
    }
  }

  void _terminerLeQuizSansTransition() {
    context.read<ParcoursCubit>().allerOeuvreSuivante();
    Navigator.pushNamedAndRemoveUntil(
        context, '/page_oeuvre_conversation', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, parcoursState) {
        if (parcoursState is! ParcoursEnCoursState) {
          return const SizedBox.shrink();
        }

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
                                      final cubit = context.read<ConversationCubit>();
                                      cubit.nettoyerConversation();

                                      // 🚨 FIX 2 : ON DIT AU CUBIT QUE L'ON A GAGNÉ POUR DÉBLOQUER L'INDICE !
                                      // ⚠️ Remplace "debloquerIndice()" par le nom exact de la méthode dans ton IndiceCubit
                                      // (ex: validerEtape(), victoire(), ajouterIndice(), etc.)
                                      context.read<IndiceCubit>().IndiceVictory();

                                      // Maintenant l'état contient bien le nouvel indice !
                                      final stateIndice = context.read<IndiceCubit>().state;

                                      String valeurIndice = "";
                                      if (stateIndice.dernierIndiceDecouvert != null) {
                                        valeurIndice = stateIndice.dernierIndiceDecouvert!.value;
                                      } else if (stateIndice.listeIndices.isNotEmpty) {
                                        valeurIndice = stateIndice.listeIndices.keys.last.value;
                                      }

                                      String cheminIndice = "";
                                      if (valeurIndice.isNotEmpty) {
                                        if (valeurIndice.startsWith('assets/')) {
                                          cheminIndice = valeurIndice;
                                        } else if (valeurIndice.startsWith('images/')) {
                                          cheminIndice = 'assets/data/$valeurIndice';
                                        } else {
                                          cheminIndice = 'assets/data/images/$valeurIndice';
                                        }
                                      }

                                      // Affiche l'overlay
                                      if (mounted) {
                                        setState(() {
                                          _cheminImageFinale = cheminIndice;
                                          _afficherOverlay = true;
                                        });
                                      }
                                    } else if (QuizReussi != null) {
                                      final cubit = context.read<ConversationCubit>();
                                      cubit.nettoyerConversation();

                                      final stateIndice = context.read<IndiceCubit>().state;
                                      cubit.ajouterElement(
                                        ConversationElementListeIndicesMessage(
                                          indices: stateIndice.listeIndices,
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