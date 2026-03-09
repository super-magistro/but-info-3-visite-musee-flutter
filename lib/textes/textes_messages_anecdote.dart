import 'dart:math';

import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';

class TextesMessagesAnecdote {
  static List<String> listeMessagesFinAnecdote = <String>[
    "C'est tout pour les anecdotes !",
    "Je n'ai plus d'anecdotes à te raconter !",
    "C'est la dernière des anecdotes que j'avais à partager !",
    "J'espère que tu as apprécié ces anecdotes !",
  ];

  static List<String> listeMessageTransition = <String>[
    "Tu veux en savoir plus ? J'en ai d'autres à te raconter.",
    'Encore une ?',
    'Une autre ?',
  ];

  static List<String> listeMessageTransitionAudio = <String>[
    'Voici une petite anecdote audio pour toi !',
    'Il est maintenant temps pour une anecdote audio !',
    'Je vais te raconter une anecdote audio !',
  ];

  static String messageProchaineAnecdote = 'Oui, super !';
  static String messagePasProchaineAnecdote = "Non, c'est bon !";
  static String messagePasserOeuvre = "Passer l'oeuvre";
  static String messageFaireLeQuiz = "Faire le quiz";
  static String messagePasAnecdote =
      "Oups 😅, j'ai un trou de mémoire, je n'ai pas d'anecdote à te raconter pour le moment.";

  static String messageAleatoire(final List<String> listeDeMessages) =>
      listeDeMessages[Random().nextInt(listeDeMessages.length)];

  static String obtenirMessageIntroAnecdote(
    final ParcoursState parcoursState,
    final Oeuvre oeuvre,
  ) =>
      parcoursState is ParcoursEnCoursState
          ? parcoursState.parcours.listeOeuvres[parcoursState.oeuvreActuelle]
                      .personnalisation.anecdotes!.length ==
                  1
              ? "J'ai une anecdote à te raconter, ça t'intéresse ?"
              : "J'ai plein d'anecdotes à te raconter, ça t'intéresse ?"
          : (oeuvre.anecdotesHorsParcours.length == 1
              ? "J'ai une anecdote à te raconter, ça t'intéresse ?"
              : "J'ai plein d'anecdotes à te raconter, ça t'intéresse ?");

  static String obtenirMessageFinAnecdote() =>
      messageAleatoire(listeMessagesFinAnecdote);

  static String obtenirMessageTransition() =>
      messageAleatoire(listeMessageTransition);

  static String obtenirMessageTransitionAudio() =>
      messageAleatoire(listeMessageTransitionAudio);

  static String obtenirMessageProchaineAnecdote() => messageProchaineAnecdote;

  static String obtenirMessagePasProchaineAnecdote() =>
      messagePasProchaineAnecdote;

  static String obtenirMessagePasserOeuvre() => messagePasserOeuvre;

  static String obtenirMessageFaireLeQuiz() => messageFaireLeQuiz;

  static String obtenirMessagePasAnecdote() => messagePasAnecdote;
}
