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
    final bool estUnAsset = cheminImage.startsWith('assets/');

    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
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
                  child: estUnAsset
                      ? Image.asset(
                    cheminImage,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.white, size: 50),
                  )
                      : Image.file(
                    File(cheminImage),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.white, size: 50),
                  ),
                ),
              ),
            ),

            Positioned(
              top: MediaQuery.of(context).padding.top,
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