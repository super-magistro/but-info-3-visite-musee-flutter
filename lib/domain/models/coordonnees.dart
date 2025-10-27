import 'package:equatable/equatable.dart';

class Coordonnees extends Equatable {

  const Coordonnees({
    required this.x,
    required this.y,
  });

  factory Coordonnees.fromJSON(dynamic json) {
    return Coordonnees(
      x: json['x'] as String,
      y: json['y'] as String,
    );
  }
  final String x;
  final String y;

  @override
  List<Object?> get props => [
        x,
        y,
      ];
}
