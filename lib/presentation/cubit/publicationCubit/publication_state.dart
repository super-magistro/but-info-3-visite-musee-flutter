part of 'publication_cubit.dart';

@immutable
abstract class PublicationState extends Equatable {}

class PublicationInitiale extends PublicationState {
  @override
  List<Object> get props => <Object>[];
}

class PublicationChargement extends PublicationState {
  @override
  List<Object> get props => <Object>[];
}

class PublicationErreurInternet extends PublicationState {
  @override
  List<Object> get props => <Object>[];
}

// état chargé
class PublicationChargee extends PublicationState {
  PublicationChargee(this.musee);
  final Musee musee;

  @override
  List<Object> get props => <Object>[
        musee,
      ];
}
