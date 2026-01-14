import 'package:flutter/material.dart';
import 'package:visite_musee/domain/viewmodels/parcours_interface.dart';

@immutable
abstract class ParcoursState {
  const ParcoursState();

  ParcoursInterface? get parcours => null;

  int? get oeuvreActuelle => null;

  Map<int, bool>? get oeuvresVues => null;
}

class ParcoursInitial extends ParcoursState {
  const ParcoursInitial();
}

class ParcoursEnCoursState extends ParcoursState {
  const ParcoursEnCoursState(
    this.parcours,
    this.oeuvreActuelle,
    this.listeMessages,
    this.oeuvresVues, {
    this.faireClignoterBoutonScan = false,
    this.scanDejaActive = false,
  });

  ParcoursEnCoursState copierAvec({
    final ParcoursInterface? parcours,
    final int? oeuvreActuelle,
    final List<Widget>? listeMessages,
    final Map<int, bool>? oeuvresVues,
    final bool? faireClignoterBoutonScan,
    final bool? scanDejaActive,
  }) =>
      ParcoursEnCoursState(
        parcours ?? this.parcours,
        oeuvreActuelle ?? this.oeuvreActuelle,
        listeMessages ?? this.listeMessages,
        oeuvresVues ?? this.oeuvresVues,
        faireClignoterBoutonScan:
            faireClignoterBoutonScan ?? this.faireClignoterBoutonScan,
        scanDejaActive: scanDejaActive ?? this.scanDejaActive,
      );

  @override
  final ParcoursInterface parcours;
  @override
  final int oeuvreActuelle;
  final List<Widget> listeMessages;
  @override
  final Map<int, bool> oeuvresVues;
  final bool faireClignoterBoutonScan;
  final bool scanDejaActive;

  int nombreOeuvresVues() {
    int count = 0;
    for (final bool vue in oeuvresVues.values) {
      if (vue) {
        count++;
      }
    }
    return count;
  }
}
