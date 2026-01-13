import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/repository/publication_repository.dart';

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
}
