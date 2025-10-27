import 'package:flutter/material.dart';
import 'package:visite_musee/domain/models/actualite.dart';

@immutable
abstract class ActualiteState {
  const ActualiteState();
}

class ActualiteInitial extends ActualiteState {
  const ActualiteInitial();
}

class ActualiteRecupereesState extends ActualiteState {
  const ActualiteRecupereesState(this.actualites);

  final List<Actualite> actualites;
}
