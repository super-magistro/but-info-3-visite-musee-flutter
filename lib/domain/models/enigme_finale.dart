import 'package:visite_musee/domain/models/indice.dart';
import 'package:visite_musee/domain/models/suspect.dart';


class EnigmeFinal {
  final String correctSuspectId;
  final int maxErrors;
  final List<String> introMessages;
  final List<String> victoryMessages;
  final List<String> defeatMessages;
  final List<Indice> indices;
  final List<Suspect> suspects;


  EnigmeFinal({
    required this.correctSuspectId,
    required this.maxErrors,
    required this.introMessages,
    required this.victoryMessages,
    required this.defeatMessages,
    required this.indices,
    required this.suspects,
  });

  factory EnigmeFinal.fromJson(Map<String, dynamic> json) {
    return EnigmeFinal(
      correctSuspectId: json['correctSuspectId'],
      maxErrors: json['maxErrors'],
      introMessages: List<String>.from(json['introMessages'] ?? []),
      victoryMessages: List<String>.from(json['victoryMessages'] ?? []),
      defeatMessages: List<String>.from(json['defeatMessages'] ?? []),
      indices: (json['indices'] as List)
          .map((i) => Indice.fromJson(i))
          .toList(),
      suspects: (json['suspects'] as List)
          .map((s) => Suspect.fromJson(s))
          .toList(),
    );
  }
}