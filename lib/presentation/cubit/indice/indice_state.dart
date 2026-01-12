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
  final Map<String, bool> listeIndices;
  /* ça s'est bien passé ouuuu? to know what we will display*/
  final IndiceEvent lastEvent;

  const IndiceState({
    required this.listeIndices,
    required this.nbIndices,
    this.lastEvent = IndiceEvent.yAR,
  });
  IndiceState copyWith({
    int? nbIndices,
    Map<String, bool>? listeIndices,
    IndiceEvent? lastEvent,
  }) {
    return IndiceState(
      nbIndices: nbIndices ?? this.nbIndices,
      listeIndices: listeIndices ?? this.listeIndices,
      lastEvent: lastEvent ?? this.lastEvent,
    );
  }
}
