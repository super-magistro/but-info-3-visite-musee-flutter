import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/question_parcours.dart';

class ParcoursScenariseState extends Equatable {
  final bool isParcoursScenariseSelected;
  final QuestionParcours? contenuParcours;

  const ParcoursScenariseState({
    this.isParcoursScenariseSelected = false,
    this.contenuParcours,
  });

  ParcoursScenariseState copyWith({
    bool? isParcoursScenariseSelected,
    QuestionParcours? contenuParcours,
  }) {
    return ParcoursScenariseState(
      isParcoursScenariseSelected:
          isParcoursScenariseSelected ?? this.isParcoursScenariseSelected,
      contenuParcours: contenuParcours ?? this.contenuParcours,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        isParcoursScenariseSelected,
        contenuParcours,
      ];
}
