class Reponse {
  final String id;
  final String titre;
  final bool bonneReponse; // Correspond à bonne_reponse dans votre schéma

  Reponse({
    required this.id,
    required this.titre,
    required this.bonneReponse,
  });

  factory Reponse.fromJson(Map<String, dynamic> json) {
    return Reponse(
      id: json['id'],
      titre: json['titre'],
      bonneReponse: json['bonne_reponse'] ?? false,
    );
  }

  bool get estBonneReponse => bonneReponse;
}
