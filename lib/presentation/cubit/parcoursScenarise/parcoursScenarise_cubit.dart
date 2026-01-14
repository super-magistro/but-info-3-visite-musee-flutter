import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/question_parcours.dart';
import 'package:visite_musee/presentation/cubit/parcoursScenarise/parcoursScenarise_state.dart';

import '../../../domain/models/musee.dart';

class ParcoursScenariseCubit extends Cubit<ParcoursScenariseState> {
  ParcoursScenariseCubit() : super(const ParcoursScenariseState());

  void selectParcoursScenarises(bool isSelected) {
    emit(state.copyWith(isParcoursScenariseSelected: isSelected));
  }

  void selectionnerParcours(QuestionParcours contenuParcours) {
    emit(state.copyWith(
      isParcoursScenariseSelected: true,
      contenuParcours: contenuParcours,
    ));
  }
}
