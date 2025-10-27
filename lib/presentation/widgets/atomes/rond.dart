import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';

class Rond extends StatelessWidget {
  const Rond({
    required this.taille,
    Key? key,
  }) : super(key: key);
  final double taille;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        color: AppCouleurs.principale,
        shape: BoxShape.circle,
      ),
    );
  }
}
