import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../organismes/camera_preview_zone.dart';
import '../atomes/camera_bouton_rond.dart';
import '../molecules/camera_barre_actions_bas.dart';

class CameraTemplate extends StatelessWidget {
  final CameraController? controller;
  final bool isCameraInitialized;
  final bool isTakingPicture;
  final String? errorMessage;
  final String? frameAssetPath;
  final IconData flashIcon;

  // Callbacks
  final VoidCallback onReturn;
  final VoidCallback onToggleFlash;
  final VoidCallback onTakePicture;
  final VoidCallback onSwitchCamera;

  const CameraTemplate({
    super.key,
    required this.controller,
    required this.isCameraInitialized,
    required this.isTakingPicture,
    this.errorMessage,
    this.frameAssetPath,
    required this.flashIcon,
    required this.onReturn,
    required this.onToggleFlash,
    required this.onTakePicture,
    required this.onSwitchCamera,
  });

  @override
  Widget build(BuildContext context) {
    // Gestion des cas d'erreur ou de chargement initial
    if (errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(errorMessage!, style: const TextStyle(color: Colors.white)),
        ),
      );
    }
    if (!isCameraInitialized || controller == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. La Vue Caméra (Organisme)
          CameraPreviewZone(controller: controller!),

          // 2. Le Cadre (Optionnel)
          if (frameAssetPath != null)
            IgnorePointer(
              child: Image.asset(
                frameAssetPath!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                cacheWidth: 400,
              ),
            ),

          // 3. Bouton Retour (Atome)
          Positioned(
            top: 10,
            left: 20,
            child: CameraBoutonRond(
              icon: Icons.close,
              onTap: onReturn,
            ),
          ),

          // 4. Bouton Flash (Atome)
          Positioned(
            top: 10,
            right: 20,
            child: CameraBoutonRond(
              icon: flashIcon,
              onTap: onToggleFlash,
            ),
          ),

          // 5. Contrôles du bas (Molécule)
          Align(
            alignment: Alignment.bottomCenter,
            child: CameraBarreActionsBas(
              onTakePicture: onTakePicture,
              onSwitchCamera: onSwitchCamera,
              isTakingPicture: isTakingPicture,
            ),
          ),
        ],
      ),
    );
  }
}