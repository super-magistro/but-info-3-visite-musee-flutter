import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/domain/models/oeuvre_personnalisee.dart';
import 'package:visite_musee/domain/repository/parcoursScenarises_repository.dart';
import 'package:visite_musee/domain/repository/parcours_repository.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/parcoursScenarise/parcoursScenarise_cubit.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_action.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_espacement.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_image_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';

import '../../../domain/models/parcours_scenarise.dart';
import '../../../domain/viewmodels/parcours_interface.dart';
import '../../../main.dart';
import '../../../routes/app_router.dart';
import '../publicationCubit/publication_cubit.dart';

class ParcoursCubit extends Cubit<ParcoursState> {
  final ParcoursRepository parcoursRepository;
  final ParcoursScenarisesRepository parcoursScenarisesRepository;
  final ParcoursScenariseCubit
      parcoursScenariseCubit; // Ajout du Cubit des questions
  final Stopwatch stopwatch = Stopwatch();

  ParcoursCubit(
      {required this.parcoursRepository,
      required this.parcoursScenarisesRepository,
      required this.parcoursScenariseCubit})
      : super(const ParcoursInitial());

  /* here i am gonna put things or the timer let's see if it works*/
  void startTimer() {
    stopwatch.reset();
    stopwatch.start();
  }

  int stopTimer() {
    stopwatch.stop();
    return stopwatch.elapsed.inMinutes;
  }

  void resetTimer() {
    stopwatch.reset();
  }

  int get elapsedMinutes => stopwatch.elapsed.inMinutes;

  bool? parcoursActuelEstScenarise() {
    if (state is! ParcoursEnCoursState) {
      return null;
    } else {
      final ParcoursEnCoursState parcoursEnCoursState =
          state as ParcoursEnCoursState;
      return parcoursEnCoursState.parcours.isScenarise;
    }
  }

  void reinitialiserAucuneAnecdoteLue() {
    if (state is! ParcoursEnCoursState) return;

    final stateEnCours = state as ParcoursEnCoursState;
    emit(stateEnCours.copierAvec(auMoinsUneAnecdote: false));
  }

  void marquerAnecdoteCommeLue() {
    if (state is! ParcoursEnCoursState) return;

    final stateEnCours = state as ParcoursEnCoursState;

    if (!stateEnCours.aLuAuMoinsUneAnecdote) {
      emit(stateEnCours.copierAvec(auMoinsUneAnecdote: true));
    }
  }

  bool aLuAuMoinsUneAnecdote() {
    if (state is! ParcoursEnCoursState) return false;

    final stateEnCours = state as ParcoursEnCoursState;
    return stateEnCours.aLuAuMoinsUneAnecdote;
  }

  void lancerParcours(
      final String idParcours, final Musee musee, bool isScenarise) {
    if (kDebugMode)
      print(
          "DEBUG CUBIT: Lancement parcours ID: $idParcours (Scénarisé: $isScenarise)");

    final ParcoursInterface? parcoursChoisi;

    if (isScenarise) {
      parcoursChoisi = parcoursScenarisesRepository
          .recupererOeuvresParcoursScenarise(idParcours, musee);

      // HYDRATATION DU CUBIT DE SCENARIO
      if (parcoursChoisi != null && parcoursChoisi is ParcoursScenarise) {
        if (kDebugMode)
          print("DEBUG CUBIT: Envoi des questions au ParcoursScenariseCubit");
        parcoursScenariseCubit.selectionnerParcours(parcoursChoisi.questions);
      }
    } else {
      parcoursChoisi =
          parcoursRepository.recupererOeuvresParcours(idParcours, musee);
    }

    if (parcoursChoisi == null) return;

    final Map<int, bool> oeuvresVues = <int, bool>{};

    for (final OeuvreParcours oeuvre in parcoursChoisi.listeOeuvres) {
      oeuvresVues[oeuvre.position] = false;
    }

    emit(
      ParcoursEnCoursState(parcoursChoisi, 0, const <Widget>[], oeuvresVues),
    );
  }

  Future<void> continuerParcours(
    final String? idOeuvre,
    final BuildContext context,
  ) async {
    if (state is! ParcoursEnCoursState) {
      return;
    }

    final ParcoursEnCoursState parcoursEnCoursState =
        state as ParcoursEnCoursState;

    final int index = parcoursEnCoursState.parcours.listeOeuvres.indexOf(
      parcoursEnCoursState.parcours.listeOeuvres.firstWhere(
        (final OeuvreParcours oeuvreParcours) =>
            oeuvreParcours.oeuvreId == idOeuvre,
      ),
    );

    allerOeuvrePrecise(index);

    if (parcoursEnCoursState.parcours.isScenarise) {
      await Navigator.pushNamed(
        context,
        '/page_quiz_conversation',
        arguments: PageQuizConversationArguments(
          getIt<PublicationCubit>().musee!,
        ),
      );
    } else {
      allerOeuvreSuivante();
      Navigator.pushNamedAndRemoveUntil(
          context, '/page_oeuvre_conversation', (route) => false);
    }
  }

  void allerOeuvreSuivante() {
    if (state is! ParcoursEnCoursState) {
      return;
    }

    final ParcoursEnCoursState parcoursState = state as ParcoursEnCoursState;

    emit(
      parcoursState.copierAvec(
        oeuvreActuelle: parcoursState.oeuvreActuelle + 1,
      ),
    );
  }

  Oeuvre? getOeuvreActuelle() {
    if (state is! ParcoursEnCoursState) {
      return null;
    }

    final ParcoursEnCoursState parcoursState = state as ParcoursEnCoursState;
    return parcoursState
        .parcours.listeOeuvres[parcoursState.oeuvreActuelle].oeuvre;
  }

  void allerOeuvrePrecise(final int position) {
    if (state is! ParcoursEnCoursState) {
      return;
    }

    final ParcoursEnCoursState parcoursState = state as ParcoursEnCoursState;

    emit(
      parcoursState.copierAvec(
        oeuvreActuelle: position,
      ),
    );
  }

  void validerOeuvreVue(final int position) {
    if (state is! ParcoursEnCoursState) {
      return;
    }

    final ParcoursEnCoursState parcoursState = state as ParcoursEnCoursState;

    parcoursState.oeuvresVues[position] = true;
    emit(
      parcoursState.copierAvec(
        oeuvresVues: parcoursState.oeuvresVues,
      ),
    );
  }

  void reinitialiserParcours() {
    emit(const ParcoursInitial());
  }

  ConversationElementTexteMessage _randomMessage(final String oeuvreName) {
    final Random random = Random();
    final int randomNumber = random.nextInt(3);
    String randomTexte = '';

    switch (randomNumber) {
      case 0:
        randomTexte = 'Tu dois maintenant trouver **';
      case 1:
        randomTexte = 'Maintenant, il faut trouver : **';
      case 2:
        randomTexte = 'Passons à la suite, **';
    }
    return ConversationElementTexteMessage(
      temporisation: 0,
      '${randomTexte + oeuvreName}**',
    );
  }

  void toggleFaireClignoterBoutonScan() {
    final bool estPremiereOeuvre = state.oeuvreActuelle == 0;

    if (!estPremiereOeuvre) {
      return;
    }

    final ParcoursEnCoursState parcoursState = state as ParcoursEnCoursState;
    final bool nouveauEtat = !parcoursState.faireClignoterBoutonScan;

    if (parcoursState.faireClignoterBoutonScan != nouveauEtat) {
      emit(
        parcoursState.copierAvec(
          faireClignoterBoutonScan: nouveauEtat,
          scanDejaActive: true,
        ),
      );
    }
  }

  List<ElementDeConversation> getConversation() {
    if (state is! ParcoursEnCoursState) {
      return <ElementDeConversation>[];
    }

    final ParcoursEnCoursState parcoursState = state as ParcoursEnCoursState;

    final Oeuvre? oeuvre = parcoursState
        .parcours.listeOeuvres[parcoursState.oeuvreActuelle].oeuvre;

    final OeuvrePersonnalisee oeuvrePersonalisee = parcoursState
        .parcours.listeOeuvres[parcoursState.oeuvreActuelle].personnalisation;

    if (oeuvre == null) {
      return <ElementDeConversation>[];
    }

    return <ElementDeConversation>[
      if (parcoursState.oeuvreActuelle == 0)
        ConversationElementTexteMessage(
          temporisation: 0,
          'Bonjour à toi et bienvenue sur le parcours **${parcoursState.parcours.titre}**',
        ),
      if (parcoursState.oeuvreActuelle == 0)
        ConversationElementTexteMessage(
          'Pour commencer tu vas devoir trouver **${parcoursState.parcours.listeOeuvres[0].oeuvre!.nom}**',
        ),
      if (parcoursState.oeuvreActuelle != 0)
        _randomMessage(
          oeuvre.nom,
        ),
      ConversationElementImageMessage(
        oeuvre.imagePrincipale.nom,
        imageDeBase: oeuvre.imageDeBase.nom,
        auteur: oeuvre.imageDeBase.auteur,
        legende: oeuvre.imageDeBase.legende,
      ),
      ConversationElementTexteMessage(
        "Trouve l'oeuvre dans le musée !",
      ),
      ConversationElementTexteMessage(
        "Elle se trouve au **${oeuvre.salle!.decoupe!.nom}** dans la salle **${oeuvre.salle!.nom}**.",
      ),
      if (parcoursState.oeuvreActuelle == 0)
        ConversationElementTexteMessage(
          "Tu peux t'aider de la carte *:% pour mieux te repérer.",
        ),
      if (oeuvrePersonalisee.localisation != null &&
          oeuvrePersonalisee.localisation != '' &&
          oeuvrePersonalisee.localisation!.length >
              25) // Localisation info is too short to be considered useful
        ConversationElementTexteMessage("${oeuvrePersonalisee.localisation}")
      else if (oeuvre.localisation != null &&
          oeuvre.localisation != '' &&
          oeuvre.localisation!.length >
              25) // Localisation info is too short to be considered useful
        ConversationElementTexteMessage("${oeuvre.localisation}"),
      if (oeuvrePersonalisee.imageLocalisation != null)
        ConversationElementImageMessage(oeuvrePersonalisee.imageLocalisation!),
      const ConversationElementTexteMessage(
        "Une fois que tu as trouvé scanne le QR Code _ pour avoir plus d'infos !",
      ),
      if (!parcoursState.scanDejaActive)
        ConversationElementAction(
          action: toggleFaireClignoterBoutonScan,
        ),
      ConversationElementEspacement(hauteur: 40.sp),
    ];
  }
}
