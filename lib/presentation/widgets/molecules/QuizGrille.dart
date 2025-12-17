import 'package:flutter/material.dart';
import 'package:visite_musee/domain/models/response.dart';
import 'package:visite_musee/presentation/widgets/atomes/QuizCase.dart';


class QuizGrille extends StatelessWidget {
  final List<Reponse> reponses;
  final List<int> indicesErreurs; // ✅ Nouvelle liste
  final Function(Reponse, int) onReponseSelected; // ✅ Ajout de l'index

  const QuizGrille({
    required this.reponses,
    required this.onReponseSelected,
    this.indicesErreurs = const [], // ✅ Défaut vide
    super.key,
  });

  static const List<Color> _paletteCouleurs = [
    Color(0xFF203BBD),
    Color(0xFFEFCE39),
    Color(0xFF008000),
    Color(0xFFE80B0B),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(reponses.length, (index) {
        final reponse = reponses[index];
        final couleur = _paletteCouleurs[index % _paletteCouleurs.length];

        // ✅ On vérifie si cette case doit être grisée
        final bool estGrisee = indicesErreurs.contains(index);

        return QuizCase(
          titre: reponse.titre,
          couleur: estGrisee ? Colors.grey[400]! : couleur, // ✅ Couleur grise si erreur
          estActive: !estGrisee, // ✅ Désactivation logique
          onTap: () => onReponseSelected(reponse, index),
        );
      }),
    );
  }
}