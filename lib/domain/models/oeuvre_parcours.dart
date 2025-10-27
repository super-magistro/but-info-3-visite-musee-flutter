import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/oeuvre_personnalisee.dart';

// ignore: must_be_immutable
class OeuvreParcours extends Equatable {
  OeuvreParcours({
    required this.oeuvreId,
    required this.position,
    required this.personnalisation,
    this.oeuvre,
  });

  factory OeuvreParcours.fromJSON(Map<String, dynamic> json) {
    try {
      return OeuvreParcours(
          oeuvreId: json['id'].toString(),
          position: json['position'] as int,
          // TODO: Pour le moment on fait [0] car on a que le francais mais bon faudra changer ça un jour
          personnalisation: json['personalisation'].length > 0
              ? OeuvrePersonnalisee.fromJSON(
                  json['personalisation'][0] as Map<String, dynamic>)
              : OeuvrePersonnalisee());
    } catch (err) {
      rethrow;
    }
  }

  final String oeuvreId;
  final int position;
  final OeuvrePersonnalisee personnalisation;
  Oeuvre? oeuvre;

  @override
  List<Object?> get props => [
        oeuvreId,
        position,
        personnalisation,
        oeuvre,
      ];
}
