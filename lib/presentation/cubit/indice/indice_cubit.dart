import 'package:flutter_bloc/flutter_bloc.dart';

import 'indice_state.dart';

class IndiceCubit extends Cubit<IndiceState> {
  IndiceCubit({
    required final int nbIndices,
    required Map<String, bool> listeIndices,
  }) : super(IndiceState(
          nbIndices: nbIndices,
          listeIndices: Map.unmodifiable(listeIndices),
        ));

  void _IndiceVictory() {
    final entry = state.listeIndices.entries.firstWhere(
      (e) => e.value == false,
      orElse: () => const MapEntry('', true),
    );

    if (entry.key.isEmpty) {
      emit(state.copyWith(lastEvent: IndiceEvent.defaite));
      return;
    }

    final updated = Map<String, bool>.from(state.listeIndices);
    updated[entry.key] = true;

    emit(
      state.copyWith(
        listeIndices: Map.unmodifiable(updated),
        lastEvent: IndiceEvent.victoire,
      ),
    );
  }

  void _IndiceDefaite() {
    emit(state.copyWith(lastEvent: IndiceEvent.defaite));
  }
}
