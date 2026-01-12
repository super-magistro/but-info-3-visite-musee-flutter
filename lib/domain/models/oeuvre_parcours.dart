import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/oeuvre_personnalisee.dart';
import 'package:visite_musee/domain/models/salle.dart';

// ignore: must_be_immutable
class OeuvreParcours extends Equatable {
  OeuvreParcours({
    required this.oeuvreId,
    required this.position,
    required this.personnalisation,
    this.oeuvre,
    this.salle,
    this.salleId,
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
            : OeuvrePersonnalisee(),
        salleId: json['salle_id'].toString(),
      );
    } catch (err) {
      rethrow;
    }
  }

  final String oeuvreId;
  final int position;
  final OeuvrePersonnalisee personnalisation;
  Oeuvre? oeuvre;
  Salle? salle;
  String? salleId;

  @override
  List<Object?> get props => [
        oeuvreId,
        position,
        personnalisation,
        oeuvre,
        salle,
        salleId,
      ];
}
