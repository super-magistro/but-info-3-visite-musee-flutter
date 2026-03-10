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
      musee = await repository.trouverPublication()
        ..hydrater();
      emit(PublicationChargee(musee!));
    } on Exception {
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
