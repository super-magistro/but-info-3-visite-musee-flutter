import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/app/app_cubit.dart';

import '../../../domain/models/response.dart';
import '../../styles/couleurs.dart';
import '../../utils/tutoriel.dart';
import '../atomes/question_quiz.dart';
import '../atomes/titre.dart';
import '../molecules/quiz_grille.dart';

class PopupQuiz extends StatefulWidget {
  final String titre;
  final String question;
  final List<Reponse> reponses;

  const PopupQuiz({
    required this.titre,
    required this.question,
    required this.reponses,
    super.key,
  });

  @override
  State<PopupQuiz> createState() => _PopupQuizState();
}

class _PopupQuizState extends State<PopupQuiz> {
  final GlobalKey titreKey = GlobalKey();
  final GlobalKey tileKey = GlobalKey();


  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appCubit = context.read<AppCubit>();

      if (!appCubit.state.tutoAuProgrammeFini) {

        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            Tutoriel.show(
                context: context,
                targets: {
                  titreKey: const TutorielEtape(
                      titre: "Bienvenue sur ton premier **quiz** !",
                      description: "Les quiz te permettent de récupérer des **indices** qui t’aideront à résoudre l’énigme finale !"
                  ),
                  tileKey: const TutorielEtape(
                      titre: "Ta première **question** !",
                      description: "La question porte toujours sur les anecdotes de l’oeuvre vue précédemment. As-tu bien tout suivi ?"
                  ),
                },
                onFinish: () {
                  appCubit.utilisateurAFiniTutoAuProgramme();
                }
            );
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      backgroundColor: AppCouleurs.actuCarrousel,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      /* on limite la hauteur de la pop up à 80% de l'écran */
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.8,
          /* pour la largeur sur tablette */
          maxWidth: 500,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              /* header non scrollable */
              Row(
                key: titreKey,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  /*sprite the zarafa en mini */
                  SizedBox(
                    width: 80,
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: 0.5,
                        child: Image.asset(
                          'assets/parcours_scenarises/calque_assets/zarafa_introduction_enigme.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome,
                                color: AppCouleurs.principale),
                            const SizedBox(width: 8),
                          ],
                        ),
                        Titre(contenu: widget.titre),
                      ],
                    ),
                  ),
                ],
              ),

              Expanded(
                  child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          QuestionQuiz(
                            question: widget.question,
                          ),

                          const SizedBox(height: 8),

                          QuizGrille(
                            reponses: widget.reponses,
                            key: tileKey,
                          ),
                        ],
                      )))
            ],
          ),
        ),
      ),
    );
  }
}