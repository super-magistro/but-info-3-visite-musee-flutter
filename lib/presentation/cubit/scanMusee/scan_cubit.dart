import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/repository/oeuvre_repository.dart';

part 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit({
    required this.oeuvre,
    required this.repository,
  }) : super(ScanInitiale());
  final OeuvreRepository repository;
  Oeuvre? oeuvre;

  Future<void> oeuvreTrouvee(String i) async {
    try {
      emit(ScanChargement());
      oeuvre = await repository.retrouverUneOeuvre(i);
      emit(ScanTrouve(oeuvre!));
    } catch (e) {
      emit(ScanErreur());
    }
  }
}
