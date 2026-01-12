import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPreviewZone extends StatelessWidget {
  final CameraController controller;

  const CameraPreviewZone({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    final size = MediaQuery.of(context).size;
    final deviceRatio = size.width / size.height;
    final scale = 1 / (controller.value.aspectRatio * deviceRatio);

    return Center(
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.topCenter,
        child: CameraPreview(controller),
      ),
    );
  }
}
