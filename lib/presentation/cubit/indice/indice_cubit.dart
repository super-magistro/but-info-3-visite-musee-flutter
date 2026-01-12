import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/indice.dart';
import 'indice_state.dart';

class IndiceCubit extends Cubit<IndiceState> {
  IndiceCubit()
      : super(const IndiceState(
          nbIndices: 0,
          listeIndices: {},
          estInitialise: false,
        ));

  void initialiserIndices(List<Indice> listeIndices) {
    debugPrint('🧠 :');
    emit(
      IndiceState(
        listeIndices: {
          for (final indice in listeIndices) indice: false,
        },
        nbIndices: listeIndices.length,
        lastEvent: IndiceEvent.yAR,
        estInitialise: true,
      ),
    );
    debugPrint('🧠 IndiceCubit INIT hash: ${identityHashCode(this)}');
  }

  void IndiceVictory() {
    debugPrint('🟢 IndiceVictory called');
    debugPrint('🧠 IndiceCubit hash: ${identityHashCode(this)}');
    debugPrint('📦 Current indices: ${state.listeIndices}');

    /* We search for the first undiscovered clue*/
    final undiscoveredEntry =
        state.listeIndices.entries.where((e) => e.value == false).toList();

    if (undiscoveredEntry.isEmpty) {
      debugPrint(' No undiscovered indice left');
      return;
    }
    final indice = undiscoveredEntry.first.key;

    /* Update map */
    final updated = Map<Indice, bool>.from(state.listeIndices);
    updated[indice] = true;

    /*Emit new state*/
    emit(
      state.copyWith(
        listeIndices: Map.unmodifiable(updated),
        lastEvent: IndiceEvent.victoire,
      ),
    );

    debugPrint('🟢 Indice emitted: $updated');
  }

  void reset() {
    emit(
      const IndiceState(
        nbIndices: 0,
        listeIndices: {},
        estInitialise: false,
      ),
    );
  }

  void _IndiceDefaite() {
    emit(state.copyWith(lastEvent: IndiceEvent.defaite));
  }
}
