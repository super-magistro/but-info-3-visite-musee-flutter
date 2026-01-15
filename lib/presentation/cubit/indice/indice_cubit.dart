import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/indice.dart';
import 'indice_state.dart';

class IndiceCubit extends Cubit<IndiceState> {
  IndiceCubit()
      : super(
          const IndiceState(
            nbIndices: 0,
            listeIndices: {},
            estInitialise: false,
            dernierIndiceDecouvert: null,
          ),
        );

  void initialiserIndices(List<Indice> listeIndices) {
    emit(
      IndiceState(
        listeIndices: {
          for (final indice in listeIndices) indice: false,
        },
        nbIndices: listeIndices.length,
        lastEvent: IndiceEvent.yAR,
        estInitialise: true,
        dernierIndiceDecouvert: null,
      ),
    );
  }

  void IndiceVictory() {
    debugPrint('🟢 IndiceVictory called');

    // 1. Trouver l'indice suivant
    final undiscovered = state.listeIndices.entries.where((e) => e.value == false).toList();

    if (undiscovered.isEmpty) {
      debugPrint('❌ No undiscovered indice left');
      return;
    }

    final indice = undiscovered.first.key;
    final updated = Map<Indice, bool>.from(state.listeIndices);
    updated[indice] = true;

    // 2. Émettre l'état de victoire
    // On s'assure que le dernierIndiceDecouvert change bien,
    // ce qui forcera le BlocListener à voir une différence.
    emit(
      state.copyWith(
        listeIndices: Map.unmodifiable(updated),
        lastEvent: IndiceEvent.victoire,
        dernierIndiceDecouvert: indice,
      ),
    );

    // 3. IMPORTANT : Reset le lastEvent après un court instant
    // pour que la prochaine victoire soit vue comme un nouvel événement.
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!isClosed) {
        emit(state.copyWith(lastEvent: IndiceEvent.yAR));
      }
    });

    debugPrint('🟢 Indice discovered: ${indice.id}');
  }

  void reset() {
    emit(
      const IndiceState(
        nbIndices: 0,
        listeIndices: {},
        estInitialise: false,
        dernierIndiceDecouvert: null,
      ),
    );
  }

  void _IndiceDefaite() {
    emit(
      state.copyWith(
        lastEvent: IndiceEvent.defaite,
      ),
    );
  }
}
