import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/response.dart';
import 'package:visite_musee/presentation/widgets/atomes/quiz_case.dart';

import '../../../utils/tutoriel_cibles.dart';
import '../../styles/couleurs.dart';
import '../../styles/polices.dart';

class QuizGrille extends StatefulWidget {
  final List<Reponse> reponses;

  const QuizGrille({
    required this.reponses,
    super.key,
  });

  @override
  State<QuizGrille> createState() => QuizGrilleState();
}

class QuizGrilleState extends State<QuizGrille> {
  int? selectedIndex;
  int? bonneReponseIndex;
  List<int> indicesDesErreurs = [];
  bool quizReussi = false;
  int nbTentatives = 0;

  void forcerSelectionTuto(int? index) {
    setState(() {
      selectedIndex = index;
    });
  }

  static final List<Icon> _choixIcones = [
    Icon(Icons.square_outlined,
        color: Colors.white,
        size: Device.screenType == ScreenType.tablet ? 40 : 20),
    Icon(Icons.circle_outlined,
        color: Colors.white,
        size: Device.screenType == ScreenType.tablet ? 40 : 20),
    Icon(Icons.star_border,
        color: Colors.white,
        size: Device.screenType == ScreenType.tablet ? 40 : 20),
    Icon(Icons.change_history,
        color: Colors.white,
        size: Device.screenType == ScreenType.tablet ? 40 : 20)
  ];

  void _selectReponse(int index) {
    if (indicesDesErreurs.contains(index) || quizReussi || nbTentatives > 2)
      return;

    setState(() {
      selectedIndex = index;
    });
  }

  void verifierReponse() {
    if (quizReussi || nbTentatives >= 2) {
      Navigator.of(context).pop(quizReussi);
      return;
    }

    if (selectedIndex == null) return;
    nbTentatives++;

    final reponse = widget.reponses[selectedIndex!];

    if (reponse.estBonneReponse) {
      setState(() {
        quizReussi = true;
        bonneReponseIndex = selectedIndex;
      });
    } else {
      setState(() {
        indicesDesErreurs.add(selectedIndex!);
        selectedIndex = null;
        HapticFeedback.mediumImpact();
      });
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.only(top: 0, bottom: 2, left: 5, right: 5),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                key: TutorielCibles.reponses,
                children: List.generate(widget.reponses.length, (index) {
                  final reponse = widget.reponses[index];
                  final icone = _choixIcones[index % _choixIcones.length];

                  final bool estErreur = indicesDesErreurs.contains(index);
                  final bool estSelectionnee = selectedIndex == index;
                  final bool estBonne = bonneReponseIndex == index;
                  Color couleur;

                  if (estBonne) {
                    couleur = Colors.green;
                  } else if (estErreur) {
                    couleur = AppCouleurs.menu;
                  } else if (estSelectionnee) {
                    couleur = AppCouleurs.principale;
                  } else {
                    couleur = AppCouleurs.gris;
                  }

                  return KeyedSubtree(
                    key: Key('quiz_answer_$index'),
                    child: QuizCase(
                      key: index == 3 ? TutorielCibles.choix : null,
                      titre: reponse.titre,
                      couleur: couleur,
                      icone: icone,
                      estActive: !estErreur,
                      onTap: () => _selectReponse(index),
                    ),
                  );
                }),
              ),
              if (quizReussi)
                AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Text("Bravo! 🐒",
                          style: AppPolices.paragrapheTexte
                              .copyWith(color: Colors.green)),
                      const SizedBox(height: 5),
                      Text("Tu peux revenir au parcours.",
                          textAlign: TextAlign.center,
                          style: AppPolices.petitTexte),
                    ],
                  ),
                )
              else if (nbTentatives >= 2)
                AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Text("Oh non... 🐒",
                          style: AppPolices.paragrapheTexte
                              .copyWith(color: Colors.red)),
                      const SizedBox(height: 5),
                      Text("Tu t'es trompé deux fois... Dommage...",
                          textAlign: TextAlign.center,
                          style: AppPolices.petitTexte),
                    ],
                  ),
                ),
              Container(
                padding: EdgeInsetsGeometry.all(16.0),
                margin: EdgeInsets.symmetric(vertical: 1.h),
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      (selectedIndex != null || quizReussi || nbTentatives >= 2)
                          ? verifierReponse
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: (quizReussi)
                        ? Colors.green
                        : nbTentatives >= 2
                            ? Colors.red[800]
                            : AppCouleurs.principale,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(45),
                    ),
                  ),
                  key: TutorielCibles.valider,
                  child: Text(
                    (quizReussi)
                        ? "Obtenir ton indice"
                        : (nbTentatives >= 2)
                            ? "Passer à la suite"
                            : "Valider",
                    style: Device.screenType == ScreenType.tablet
                        ? AppPolices.paragrapheTexteEnGras.copyWith(
                            color: AppCouleurs.blanc,
                          )
                        : AppPolices.petitTexteMisEnAvant.copyWith(
                            color: AppCouleurs.blanc,
                          ),
                  ),
                ),
              )
            ],
          ),
        ));
  }
}
