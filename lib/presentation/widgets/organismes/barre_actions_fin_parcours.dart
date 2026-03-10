import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BarreActionsFinParcours extends StatelessWidget {
  final VoidCallback onCameraPressed;
  final VoidCallback onNoterPressed;
  final bool isRated;

  const BarreActionsFinParcours({
    required this.onCameraPressed,
    required this.onNoterPressed,
    this.isRated = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // BOUTON NOTER (disparaît si déjà noté)
        if (!isRated)
          Expanded(
            child: SizedBox(
              height: 56,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AppCouleurs.principale,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: onNoterPressed,
                child: Texte(
                  contenu: "Noter le parcours",
                  taille: AppPolices.boutonTexte1,
                ),
              ),
            ),
          ),
        
        if (!isRated) const SizedBox(width: 16),

        // BOUTON CAMÉRA
        SizedBox(
          height: 56,
          width: 56,
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: AppCouleurs.principale,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              padding: EdgeInsets.zero,
            ),
            onPressed: onCameraPressed,
            child: const Icon(Icons.camera_alt, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
