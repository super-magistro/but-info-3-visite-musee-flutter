import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/decoupe.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';


part 'changer_carte_state.dart';

class ChangerCarteCubit extends Cubit<CarteState> {
  ChangerCarteCubit(CarteInitial initialState) : super(initialState);

  void changerCarte(Map<Decoupe, List<Oeuvre>> paireActuelle) {
    emit(CarteChangee(
      paireActuelle
    ,),);
  }
}
