// ignore_for_file: avoid_dynamic_calls
import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/anecdotes.dart';

class OeuvrePersonnalisee extends Equatable {
  const OeuvrePersonnalisee({
    this.description,
    this.imageLocalisation,
    this.localisation,
    this.anecdotes,
  });

  factory OeuvrePersonnalisee.fromJSON(final Map<String, dynamic> json) =>
      OeuvrePersonnalisee(
        description: json['descriptionPersonnalisee'] as String?,
        localisation: json['localisationOeuvre'] as String?,
        imageLocalisation: json['imageLocalisationOeuvre'] != null
            ? json['imageLocalisationOeuvre']['url'].split('/').last as String?
            : null,
        anecdotes: json['anecdotes'] == null
            ? <Anecdotes>[]
            : List<Map<String, dynamic>>.from(
                json['anecdotes'] as Iterable<dynamic>,
              ).map(Anecdotes.fromJson).toList(),
      );

  final String? localisation;
  final String? imageLocalisation;
  final String? description;
  final List<Anecdotes>? anecdotes;

  @override
  List<Object?> get props => <Object?>[
        description,
        localisation,
        imageLocalisation,
      ];
}
