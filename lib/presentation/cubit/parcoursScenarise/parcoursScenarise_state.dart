import 'package:equatable/equatable.dart';

class ParcoursScenariseState extends Equatable {
  final bool isParcoursScenariseSelected;

  const ParcoursScenariseState({
    this.isParcoursScenariseSelected = false,
  });

  ParcoursScenariseState copyWith({
    bool? isParcoursScenariseSelected,
  }) {
    return ParcoursScenariseState(
      isParcoursScenariseSelected:
          isParcoursScenariseSelected ?? this.isParcoursScenariseSelected,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        isParcoursScenariseSelected,
      ];
}
