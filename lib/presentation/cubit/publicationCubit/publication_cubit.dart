import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/repository/publication_repository.dart';

import '../../../domain/models/parcours_scenarise.dart';
import '../../../domain/repository/notation_repository.dart';

part 'publication_state.dart';

class PublicationCubit extends Cubit<PublicationState> {
  PublicationCubit(
    this.repository,
    this.musee,
  ) : super(PublicationInitiale());
  final PublicationRepository repository;
  Musee? musee;

  Future<void> publicationTrouvee() async {
    try {
      emit(PublicationChargement());

      musee = await repository.trouverPublication();

      if (musee != null) {
        musee!.hydrater();
        emit(PublicationChargee(musee!));
      } else {
        // Cas où le repository renvoie null sans faire d'exception
        print("🛑 ERREUR : Le repository a renvoyé un musée null");
        emit(
            PublicationErreurInternet()); // Ou un autre état d'erreur si tu en as un
      }
    } catch (e, stacktrace) {
      // On capture TOUTES les erreurs (Exception et Error) et on les affiche !
      print("🚨 CRASH DANS PUBLICATION CUBIT :");
      print("Erreur : $e");
      print("Stacktrace : $stacktrace");

      emit(PublicationErreurInternet());
    }
  }

  Future<void> chargerNotesScenarisees() async {
    if (state is! PublicationChargee || musee == null) return;

    final notationRepo = NotationRepository();
    bool changementEffectue = false;

    // Accès à la liste
    final parcoursList = musee!.contenuFr.parcoursScenarise;

    for (int i = 0; i < parcoursList.length; i++) {
      final p = parcoursList[i];

      final data = await notationRepo.getNoteEtTemps(p.id);

      if (data != null) {
        // MISE À JOUR RÉELLE : On remplace l'élément dans la liste
        parcoursList[i] = p.copyWith(
          notation: (data['notation'] as num?)?.toDouble(),
          nbNotation: data['nbNotation']
              as int?, // Assure-toi que l'API renvoie bien ça
          temps: data['temps'] as int?,
        );
        changementEffectue = true;
      }
    }

    if (changementEffectue) {
      emit(PublicationChargee(musee!));
      debugPrint("State ré-émis avec les nouvelles notes");
    }
  }
}
