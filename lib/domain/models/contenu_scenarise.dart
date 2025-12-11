import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';

class ContenuScenarise extends Equatable {
  final List<ParcoursScenarise> parcoursScenarises;

  const ContenuScenarise({
    required this.parcoursScenarises,
  });

  factory ContenuScenarise.fromJSON(final Map<String, dynamic> json) {
    try {
      return ContenuScenarise(
        parcoursScenarises: List<Map<String, dynamic>>.from(
          json['parcours'] as Iterable<dynamic>,
        ).map(ParcoursScenarise.fromJSON).toList(),
      );
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  List<Object?> get props => [parcoursScenarises];
}
