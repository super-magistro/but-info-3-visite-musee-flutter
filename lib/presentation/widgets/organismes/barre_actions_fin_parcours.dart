import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/molecules/selecteur_note.dart';

class BarreActionsFinParcours extends StatelessWidget {
  final VoidCallback onHomePressed;
  final VoidCallback onCameraPressed;
  final double note;
  final Function(double) onNoteChanged;

  const BarreActionsFinParcours({
    required this.onHomePressed,
    required this.onCameraPressed,
    required this.note,
    required this.onNoteChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ÉVALUATION (STARS)
        Expanded(
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppCouleurs.principale,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: SelecteurNote(
                note: note,
                onNoteChanged: onNoteChanged,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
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
