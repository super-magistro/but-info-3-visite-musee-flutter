import 'package:flutter/material.dart';
import '../atomes/camera_declencheur.dart';

class CameraBarreActionsBas extends StatelessWidget {
  final VoidCallback onTakePicture;
  final VoidCallback onSwitchCamera;
  final bool isTakingPicture;

  const CameraBarreActionsBas({
    super.key,
    required this.onTakePicture,
    required this.onSwitchCamera,
    required this.isTakingPicture,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40.0, left: 20, right: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 48),

          CameraDeclencheur(
            onPressed: onTakePicture,
            isTakingPicture: isTakingPicture,
          ),

          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white, size: 32),
            onPressed: onSwitchCamera,
          ),
        ],
      ),
    );
  }
}