import 'package:visite_musee/domain/models/indice.dart';

enum IndiceEvent { victoire, defaite, neutre }

class IndiceState {
  final Map<Indice, bool> listeIndices;
  final Indice? dernierIndiceDecouvert;
  final IndiceEvent lastEvent;
  final bool estInitialise;

  const IndiceState({
    required this.listeIndices,
    this.dernierIndiceDecouvert,
    this.lastEvent = IndiceEvent.neutre,
    this.estInitialise = false,
  });

  int get nbIndices => listeIndices.length - 1;

  int get nbIndiceDecouverts => listeIndices.values.where((v) => v == true).length;

  IndiceState copyWith({
    Map<Indice, bool>? listeIndices,
    Indice? dernierIndiceDecouvert,
    IndiceEvent? lastEvent,
    bool? estInitialise,
  }) {
    return IndiceState(
      listeIndices: listeIndices ?? this.listeIndices,
      dernierIndiceDecouvert: dernierIndiceDecouvert ?? this.dernierIndiceDecouvert,
      lastEvent: lastEvent ?? this.lastEvent,
      estInitialise: estInitialise ?? this.estInitialise,
    );
  }
}