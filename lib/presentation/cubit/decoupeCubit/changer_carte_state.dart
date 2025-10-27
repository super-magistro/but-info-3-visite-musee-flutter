part of 'changer_carte_cubit.dart';

@immutable
abstract class CarteState extends Equatable {}

class CarteInitial extends CarteState {

  CarteInitial(this.paireDefaut);
  final Map<Decoupe, List<Oeuvre>> paireDefaut;

  @override
  List<Object?> get props => [
        paireDefaut,
      ];
}

class CarteChangement extends CarteState {
  @override
  List<Object?> get props => [];
}

class CarteChangee extends CarteState {

  CarteChangee(this.paireActuelle);
  final Map<Decoupe, List<Oeuvre>> paireActuelle;

  @override
  List<Object?> get props => [
        paireActuelle,
      ];
}
