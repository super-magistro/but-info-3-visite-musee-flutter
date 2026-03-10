import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';

class ContenuLangue extends Equatable {
  const ContenuLangue({
    required this.oeuvres,
    required this.parcours,
    required this.parcoursMoment,
    required this.parcoursScenarise,
  });

  factory ContenuLangue.fromJSON(
      Map<String, dynamic> json, List<dynamic> balises) {
    try {
      return ContenuLangue(
        oeuvres: List<Map<String, dynamic>>.from(json['oeuvres'] as Iterable)
            .map((e) => Oeuvre.fromJSON(e, balises))
            .toList(),
        parcours: List<Map<String, dynamic>>.from(json['parcours'] as Iterable)
            .map((e) => Parcours.fromJSON(e))
            .toList(),
        parcoursMoment: Parcours.fromJSON(
          List<Map<String, dynamic>>.from(json['parcours'] as Iterable<dynamic>)
              .firstWhere(
            (element) => element['id'] == json['parcoursMoment'],
          ),
        ),
        parcoursScenarise: json['parcoursScenarise'] != null
            ? List<ParcoursScenarise>.from(
                (json['parcoursScenarise'] as Iterable)
                    .map((e) => ParcoursScenarise.fromJSON(e)))
            : [],
      );
    } catch (e) {
      rethrow;
    }
  }

  final List<Oeuvre> oeuvres;
  final List<Parcours> parcours;
  final Parcours parcoursMoment;
  final List<ParcoursScenarise> parcoursScenarise;

  @override
  List<Object?> get props =>
      [oeuvres, parcours, parcoursMoment, parcoursScenarise];
}
