import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/decoupe.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/repository/decoupe_repository.dart';

part 'decoupe_state.dart';

class DecoupeCubit extends Cubit<DecoupeState> {
  DecoupeCubit(
    this.repository,
    this.paireDecoupeListeOeuvre,
  ) : super(DecoupeInitial());
  final DecoupeRepository repository;
  Map<Decoupe, List<Oeuvre>> paireDecoupeListeOeuvre;
  late Map<Decoupe, List<Oeuvre>> paireDecoupeListeOeuvreDefault;

  void metDecoupeDefault() {
    paireDecoupeListeOeuvreDefault = <Decoupe, List<Oeuvre>>{};
    for (final Decoupe decoupe in paireDecoupeListeOeuvre.keys) {
      if (decoupe.defaut) {
        paireDecoupeListeOeuvreDefault = <Decoupe, List<Oeuvre>>{
          decoupe: paireDecoupeListeOeuvre[decoupe]!,
        };
      }
    }
  }

  Future<void> decoupeTrouvee() async {
    try {
      emit(DecoupeChargement());
      paireDecoupeListeOeuvre = await repository.retrouverPaireDecoupOeuvres();
      print("nb paires : ${paireDecoupeListeOeuvre.length}");
      if (paireDecoupeListeOeuvre.isEmpty) {
        emit(DecoupeVide());
        return;
      }
      metDecoupeDefault();
      emit(DecoupeCharge(paireDecoupeListeOeuvre));
    } on Exception catch (_) {
      emit(DecoupeErreur());
    }
  }
}
