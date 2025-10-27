import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/actualite.dart';
import 'package:visite_musee/domain/repository/actualite_repository.dart';
import 'package:visite_musee/presentation/cubit/actualite/actualite_state.dart';

class ActualiteCubit extends Cubit<ActualiteState> {
  late final ActualiteRepository repository;

  ActualiteCubit(ActualiteRepository repository)
      : super(const ActualiteInitial()) {
    this.repository = repository;
  }

  void recupererActualites() {
    emit(const ActualiteInitial());
    repository.recupererActualites().then((List<Actualite> actualites) =>
        emit(ActualiteRecupereesState(actualites)));
  }
}
