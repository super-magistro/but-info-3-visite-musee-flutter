import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart'; // 🚨 IMPORTANT : Pour .w et .sp
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class IndiceImageMessage extends ElementDeConversationWidget {
  final String image;
  final String? imageFocus;
  final String? auteur;
  final String? legende;
  final ConversationTheme theme;

  const IndiceImageMessage({
    required this.image,
    this.imageFocus,
    this.auteur,
    this.legende,
    this.theme = ConversationTheme.SOMBRE,
    super.key,
    // 🚨 Ajoutez ceci si votre classe parente exige ces paramètres :
    super.messagePrendTouteLaLargeur = false,
  });

  @override
  Widget build(BuildContext context) {
    // Détermination des couleurs selon le thème
    final Color bulleColor = theme == ConversationTheme.SOMBRE
        ? const Color(0xFF1A1A1A) // Gris très foncé (sombre)
        : Colors.white;

    final Color textColor = theme == ConversationTheme.SOMBRE
        ? AppCouleurs.blanc
        : AppCouleurs.noir;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: BoxConstraints(maxWidth: 75.w), // Utilise responsive_sizer
          decoration: BoxDecoration(
            color: bulleColor,
            borderRadius: const BorderRadius.only(
              bottomRight: Radius.circular(25),
              topRight: Radius.circular(25),
              topLeft: Radius.circular(25),
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Log pour débogage
                    print("Erreur de chargement d'image : $image");
                    return Container(
                      height: 150,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.broken_image, color: Colors.red, size: 40),
                      ),
                    );
                  },
                ),
              ),
              if (auteur != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    "© $auteur",
                    style: TextStyle(
                      color: textColor.withOpacity(0.7),
                      fontSize: 10.sp,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (legende != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12),
            child: SizedBox(
              width: 70.w,
              child: Text(
                legende!,
                style: TextStyle(
                  color: AppCouleurs.gris,
                  fontSize: 13.sp,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
      ],
    );
  }
}