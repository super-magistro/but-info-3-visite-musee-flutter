import 'package:equatable/equatable.dart';

sealed class GalerieState extends Equatable {
  const GalerieState();

  @override
  List<Object?> get props => [];
}

final class GalerieInitial extends GalerieState {
  const GalerieInitial();
}

final class GalerieChargement extends GalerieState {
  const GalerieChargement();
}

final class GalerieChargee extends GalerieState {
  // Une Map où la clé est le nom de l'album (ex: "Camera")
  // et la valeur est la liste des chemins d'images.
  final Map<String, List<String>> albums;

  const GalerieChargee({required this.albums});

  bool get estVide => albums.isEmpty;

  @override
  List<Object?> get props => [albums];
}

final class GalerieErreur extends GalerieState {
  const GalerieErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class GalerieDossierInexistant extends GalerieState {
  final String chemin;
  const GalerieDossierInexistant(this.chemin);
}
