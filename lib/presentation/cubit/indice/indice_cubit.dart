import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/indice.dart';
import 'indice_state.dart';

class IndiceCubit extends Cubit<IndiceState> {
  IndiceCubit()
      : super(
    const IndiceState(
      listeIndices: {},
      estInitialise: false,
    ),
  );

  /// Initialise le Cubit avec les indices de l'énigme finale du parcours
  void initialiserIndices(List<Indice> indicesDeLAppi) {
    emit(
      IndiceState(
        listeIndices: {
          for (final indice in indicesDeLAppi) indice: false,
        },
        estInitialise: true,
        lastEvent: IndiceEvent.neutre,
      ),
    );
  }

  /// Débloque l'indice suivant dans la map
  void IndiceVictory() {
    final entreesNonDecouvertes = state.listeIndices.entries.where((e) => e.value == false).toList();

    if (entreesNonDecouvertes.isEmpty) {
      return;
    }

    final prochainIndice = entreesNonDecouvertes.first.key;

    final updatedMap = Map<Indice, bool>.from(state.listeIndices);
    updatedMap[prochainIndice] = true;

    emit(
      state.copyWith(
        listeIndices: updatedMap,
        dernierIndiceDecouvert: prochainIndice,
        lastEvent: IndiceEvent.victoire,
      ),
    );

    Future.delayed(const Duration(milliseconds: 100), () {
      if (!isClosed) {
        emit(state.copyWith(lastEvent: IndiceEvent.neutre));
      }
    });
  }

  void indiceDefaite() {
    emit(state.copyWith(lastEvent: IndiceEvent.defaite));
  }

  void reset() {
    emit(const IndiceState(listeIndices: {}, estInitialise: false));
  }
}