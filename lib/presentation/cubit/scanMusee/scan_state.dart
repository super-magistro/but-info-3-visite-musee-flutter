part of 'scan_cubit.dart';

@immutable
abstract class ScanState extends Equatable {}

class ScanInitiale extends ScanState {
  @override
  List<Object?> get props => [];
}

class ScanChargement extends ScanState {
  @override
  List<Object?> get props => [];
}

class ScanTrouve extends ScanState {

  ScanTrouve(this.oeuvre);
  final Oeuvre oeuvre;

  @override
  List<Object?> get props => [
        oeuvre,
      ];
}

class ScanErreur extends ScanState {
  @override
  List<Object?> get props => [];
}
