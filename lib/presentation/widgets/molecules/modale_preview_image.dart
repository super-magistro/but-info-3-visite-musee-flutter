import 'dart:io';
import 'package:flutter/material.dart';

class ModalePreviewImage extends StatelessWidget {
  final String cheminImage;

  const ModalePreviewImage({
    required this.cheminImage,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Le GestureDetector global : si on clique n'importe où, ça ferme
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Scaffold(
        backgroundColor: Colors.transparent, // Laisse voir le fond sombre de la modale
        body: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              // toucher l'image ne fermera pas la modale
              child: GestureDetector(
                onTap: () {},
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 1.0,
                  maxScale: 5.0,
                  child: Image.file(
                    File(cheminImage),
                    fit: BoxFit.contain, // Garde les proportions de l'image
                  ),
                ),
              ),
            ),

            // Cette croix ferme la modale aussi pour être sur que l'utilisateur comprenne qu'il peut fermer la modal
            Positioned(
              top: MediaQuery.of(context).padding.top, // Evite l'encoche du téléphone
              right: 10,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 24),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
