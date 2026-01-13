import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';

class BarreActionsFinParcours extends StatelessWidget {
  final VoidCallback onHomePressed;
  final VoidCallback onCameraPressed;

  const BarreActionsFinParcours({
    required this.onHomePressed,
    required this.onCameraPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppCouleurs.principale,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          onPressed: onHomePressed,
          child: const Text(
            "Page d'accueil",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),

        // BOUTON CAMÉRA
        FloatingActionButton(
          heroTag: "btn_photo_final",
          backgroundColor: AppCouleurs.principale,
          onPressed: onCameraPressed,
          child: const Icon(Icons.camera_alt, color: Colors.white),
        ),
      ],
    );
  }
}