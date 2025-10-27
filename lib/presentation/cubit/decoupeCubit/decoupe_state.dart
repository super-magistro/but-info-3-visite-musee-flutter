part of 'decoupe_cubit.dart';

@immutable
abstract class DecoupeState extends Equatable {}

class DecoupeInitial extends DecoupeState {
  @override
  List<Object?> get props => [];
}

class DecoupeChargement extends DecoupeState {
  @override
  List<Object?> get props => [];
}

class DecoupeCharge extends DecoupeState {
  DecoupeCharge(this.mapDecoupeListeOeuvre);
  final Map<Decoupe, List<Oeuvre>> mapDecoupeListeOeuvre;

  @override
  List<Object?> get props => [
        mapDecoupeListeOeuvre,
      ];
}

class DecoupeErreur extends DecoupeState {
  @override
  List<Object?> get props => [];
}

class DecoupeVide extends DecoupeState {
  @override
  List<Object?> get props => [];
}
