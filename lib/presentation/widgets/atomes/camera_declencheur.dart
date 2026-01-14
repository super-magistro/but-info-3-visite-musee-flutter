import 'package:flutter/material.dart';

class CameraDeclencheur extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isTakingPicture;

  const CameraDeclencheur({
    super.key,
    required this.onPressed,
    required this.isTakingPicture,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.large(
      backgroundColor: Colors.white,
      shape: const CircleBorder(),
      onPressed: onPressed,
      child: isTakingPicture
          ? const CircularProgressIndicator(color: Colors.black)
          : const Icon(Icons.camera_alt, color: Colors.black),
    );
  }
}
