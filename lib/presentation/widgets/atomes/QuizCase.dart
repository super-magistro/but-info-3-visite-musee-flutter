import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class QuizCase extends StatelessWidget {
  final String titre;
  final Color couleur;
  final VoidCallback onTap;
  final bool estActive; // ✅ Ajouté

  const QuizCase({
    required this.titre,
    required this.couleur,
    required this.onTap,
    this.estActive = true, // ✅ Défaut à true
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: estActive ? onTap : null, // ✅ Bloque le clic si inactive
      child: Opacity(
        opacity: estActive ? 1.0 : 0.4, // ✅ Grise visuellement
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 1.h),
          padding: EdgeInsets.symmetric(vertical: 2.h),
          width: double.infinity,
          decoration: BoxDecoration(
            color: estActive ? couleur.withOpacity(0.8) : Colors.grey, // ✅ Devient gris
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              if (estActive) // ✅ Enlève l'ombre si inactive
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Center(
            child: Text(
              titre,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }
}