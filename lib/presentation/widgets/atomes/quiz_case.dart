import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../utils/text_formatter.dart';
import '../../styles/couleurs.dart';
import '../../styles/polices.dart';

class QuizCase extends StatelessWidget {
  final String titre;
  final Color couleur;
  final VoidCallback onTap;
  final bool estActive; // ✅ Ajouté
  final Icon icone;

  const QuizCase({
    required this.titre,
    required this.couleur,
    required this.onTap,
    this.estActive = true, // ✅ Défaut à true
    required this.icone,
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
          padding: EdgeInsets.symmetric(vertical: 0.h),
          width: double.infinity,
          decoration: BoxDecoration(
            color: couleur,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              if (estActive) // ✅ Enlève l'ombre si inactive
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(
                Device.screenType == ScreenType.tablet ? 25.0 : 16.0),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                spacing: 16.0,
                children: [
                  icone,
                  TextFormatter.formatterTexte(
                    titre,
                    estActive ? AppCouleurs.blanc : Colors.white54,
                    baseStyle: AppPolices.paragrapheTexte,
                  ),
                  if (!estActive) Icon(Icons.cancel, color: Colors.white54),
                ]),
          ),
        ),
      ),
    );
  }
}
