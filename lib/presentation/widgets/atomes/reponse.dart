import 'package:flutter/material.dart';

class Response extends StatelessWidget {
  final String imageUrl;

  /// La couleur du contour (bordure) de la case.
  final Color borderColor;

  /// La taille (largeur et hauteur) de la case.
  final double size;

  /// L'épaisseur de la bordure.
  final double borderStrokeWidth;

  const Response({
    super.key,
    required this.imageUrl,
    required this.borderColor,
    this.size = 120.0,
    this.borderStrokeWidth = 5.0,
  });

  @override
  Widget build(BuildContext context) {
    // Le Container extérieur sert de bordure et définit la taille globale.
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        // Utilisation de la couleur de bordure passée en paramètre
        border: Border.all(
          color: borderColor,
          width: borderStrokeWidth,
        ),
        // Coins arrondis pour la bordure
        borderRadius: BorderRadius.circular(15.0),
      ),
      
      // Le ClipRRect permet d'arrondir les coins de l'image elle-même.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.0), // Rayon plus petit que le conteneur
        child: Image.asset(
          // Assurez-vous que l'image est bien dans vos assets
          imageUrl,
          fit: BoxFit.cover,
          // S'assure que l'image prend bien toute la place disponible
          width: size,
          height: size,
          // Vous pouvez ajouter un placeholder ou un mécanisme de gestion d'erreur ici si nécessaire
        ),
      ),
    );
  }
}

// --- Exemple d'Utilisation ---

// Pour tester, vous pouvez l'utiliser comme ceci dans votre widget:
/*
class TestPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test Molécule')),
      body: Center(
        child: SuspectImageMolecule(
          // Assurez-vous que cette image existe dans votre fichier pubspec.yaml
          imageUrl: 'assets/chimpanze.png',
          borderColor: Colors.red,
          size: 140.0,
        ),
      ),
    );
  }
}
*/