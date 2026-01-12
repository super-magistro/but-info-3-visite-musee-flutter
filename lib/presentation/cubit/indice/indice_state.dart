import '../../../domain/models/indice.dart';

/**
 * @brief state that contains the clues and if they have been discovered or not.
 */
enum IndiceEvent {
  victoire,
  defaite,
  yAR,
}

class IndiceState {
  /* total number of clues*/
  final int nbIndices;
  /* List with the passed clues*/
  final Map<Indice, bool> listeIndices;
  /* ça s'est bien passé ouuuu? to know what we will display*/
  final IndiceEvent lastEvent;
  final bool estInitialise; // si on change de parcours

  const IndiceState({
    required this.listeIndices,
    required this.nbIndices,
    this.lastEvent = IndiceEvent.yAR,
    this.estInitialise = false,
  });

  /*
  const IndiceState.initial(this.estInitialise)
      : nbIndices = 0,
        listeIndices = const {},
        lastEvent = IndiceEvent.yAR;*/

  IndiceState copyWith(
      {int? nbIndices,
      Map<Indice, bool>? listeIndices,
      IndiceEvent? lastEvent,
      bool? estInitialise}) {
    return IndiceState(
      nbIndices: nbIndices ?? this.nbIndices,
      listeIndices: listeIndices ?? this.listeIndices,
      lastEvent: lastEvent ?? this.lastEvent,
      estInitialise: estInitialise ?? this.estInitialise,
    );
  }
}
