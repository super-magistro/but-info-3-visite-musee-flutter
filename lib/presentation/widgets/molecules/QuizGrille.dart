import 'package:flutter/material.dart';
import 'package:visite_musee/domain/models/response.dart';
import 'package:visite_musee/presentation/widgets/atomes/QuizCase.dart';


class QuizGrille extends StatelessWidget {
  final List<Reponse> reponses;
  final Function(Reponse) onReponseSelected;

  const QuizGrille({
    required this.reponses,
    required this.onReponseSelected,
    super.key,
  });

  // Liste des couleurs fixes par ordre d'apparition dans la maquette
  static const List<Color> _paletteCouleurs = [
    Color(0xFFB19CD9), // Violet (Singe hurleur)
    Color(0xFFD2B48C), // Sable/Doré (Mandrill)
    Color(0xFF008000), // Vert (Macron)
    Color(0xFFE5A1A1), // Rose/Rouge (Orang-outan)
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(reponses.length, (index) {
        final reponse = reponses[index];

        // On récupère la couleur selon l'index (boucle si plus de 4)
        final couleur = _paletteCouleurs[index % _paletteCouleurs.length];

        return QuizCase(
          titre: reponse.titre,
          couleur: couleur,
          onTap: () => onReponseSelected(reponse),
        );
      }),
    );
  }
}