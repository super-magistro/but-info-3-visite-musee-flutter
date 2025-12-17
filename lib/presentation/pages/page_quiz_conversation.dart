import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/quizz.dart';
import 'package:visite_musee/domain/repository/quiz_repository.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_quitter_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/info_parcours_en_cours.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_quiz_message.dart';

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

  Future<void> _initialiserContenuQuiz() async {
    try {
      final quiz = await QuizRepository.trouverQuizDuMusee();

      if (!mounted) return;
      setState(() => _isLoading = false);

      conversationCubit.ajouterElements([
        const ConversationElementTexteMessage(
          "C'est l'heure du défi ! Réponds correctement pour continuer l'aventure.",
          temporisation: 500,
        ),
        // ✅ Correction ici : retrait du 'const' car quiz.question est une variable
        ConversationElementTexteMessage(
          quiz.question,
          temporisation: 500,
        ),
        _buildQuizElement(quiz),
      ]);
    } catch (e) {
      _terminerLeQuiz();
    }
  }

  ConversationElementQuiz _buildQuizElement(Quiz quiz) {
    return ConversationElementQuiz(
      quiz: quiz,
      // On passe la liste des index déjà cliqués au widget pour qu'il les grise
      indicesErreurs: _indicesCliques,
      onAction: (reponse, index) { // On récupère aussi l'index du bouton cliqué
        if (reponse.bonneReponse) {
          // --- VICTOIRE ---
          conversationCubit.ajouterElement(
            const ConversationElementTexteMessage("Excellent ! Tu as l'œil !"),
          );
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              context.read<ParcoursCubit>().allerOeuvreSuivante();
              _terminerLeQuiz();
            }
          });
        } else {
          // --- ERREUR ---
          setState(() {
            conversationCubit.supprimerDernierMessage();
            _errorCount++;
            _indicesCliques.add(index);
          });

          if (_errorCount >= 2) {
            // DEUXIÈME CHANCE PERDUE
            conversationCubit.ajouterElement(
              ConversationElementTexteMessage(
                "Dommage ! La réponse était : ${quiz.reponses.firstWhere((e) => e.bonneReponse).titre}",
              ),
            );
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                context.read<ParcoursCubit>().allerOeuvreSuivante();
                _terminerLeQuiz();
              }
            });
          } else {
            // PREMIÈRE CHANCE PERDUE
            conversationCubit.ajouterElement(
              const ConversationElementTexteMessage("Ce n'est pas ça... Il te reste une chance !"),
            );
            conversationCubit.ajouterElement(
                _buildQuizElement(quiz)
            );
          }
        }
      },
    );
  }

  void _terminerLeQuiz() {
    // Logique pour passer à la suite du parcours via le ParcoursCubit
    final state = context.read<ParcoursCubit>().state;
    if (state is ParcoursEnCoursState) {
      // Vous appelez ici votre navigation vers l'étape suivante
      Navigator.pushNamedAndRemoveUntil(context, '/page_oeuvre_conversation', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (context, parcoursState) {
        if (parcoursState is! ParcoursEnCoursState) return const SizedBox.shrink();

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
                        vertical: AppEspacements.petit
                    ),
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
                      ? const Center(child: CircularProgressIndicator(color: AppCouleurs.noir))
                      : Conversation(
                    conversationCubit: conversationCubit,
                    scrollable: true, // Pour pouvoir scroller si le quiz est long
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}