import 'dart:async';
import 'dart:io';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:visite_musee/presentation/utils/photo_service.dart';

import '../widgets/atomes/camera_bouton_rond.dart';
import '../widgets/atomes/camera_declencheur.dart';
import '../widgets/molecules/bouton_retour.dart';

class CameraScreen extends StatefulWidget {
  final String? frameAssetPath;
  final String nomParcours;
  final String nomMusee;

  const CameraScreen({
    super.key,
    this.frameAssetPath,
    required this.nomParcours,
    required this.nomMusee,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Caméra
          CameraAwesomeBuilder.custom(
            saveConfig: SaveConfig.photo(mirrorFrontCamera: true),
            previewFit: CameraPreviewFit.contain, // Pas de zoom
            sensorConfig: SensorConfig.single(
              sensor: Sensor.position(SensorPosition.back),
              aspectRatio: CameraAspectRatios.ratio_4_3, // Format natif
              flashMode: FlashMode.none,
            ),
            builder: (cameraState, preview) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.frameAssetPath != null)
                    IgnorePointer(
                      child: Image.asset(
                        widget.frameAssetPath!,
                        fit: BoxFit.contain,
                        cacheWidth: 400,
                      ),
                    ),
                  SafeArea(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              BoutonRetour(
                                onTap: () async => Navigator.pop(context),
                              ),
                              StreamBuilder<FlashMode>(
                                stream: cameraState.sensorConfig.flashMode$,
                                builder: (context, snapshot) {
                                  final currentMode =
                                      snapshot.data ?? FlashMode.none;
                                  return CameraBoutonRond(
                                    icon: _getFlashIcon(currentMode),
                                    onTap: () {
                                      final next =
                                          _getNextFlashMode(currentMode);
                                      try {
                                        cameraState.sensorConfig
                                            .setFlashMode(next);
                                      } catch (e) {
                                        debugPrint("Flash err: $e");
                                      }
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // Bas
                        Padding(
                          padding: const EdgeInsets.only(
                              bottom: 30, left: 30, right: 30),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const SizedBox(width: 48),
                              CameraDeclencheur(
                                isTakingPicture: _isProcessing,
                                onPressed: () => _takePicture(cameraState),
                              ),
                              Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black54,
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.cameraswitch_outlined,
                                      color: Colors.white, size: 30),
                                  onPressed: () {
                                    cameraState.switchCameraSensor();
                                    cameraState.sensorConfig
                                        .setFlashMode(FlashMode.none);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),

          // Loader
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                  child: CircularProgressIndicator(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  IconData _getFlashIcon(FlashMode mode) {
    switch (mode) {
      case FlashMode.none:
        return Icons.flash_off;
      case FlashMode.on:
        return Icons.flash_on;
      case FlashMode.auto:
        return Icons.flash_auto;
      case FlashMode.always:
        return Icons.highlight;
    }
  }

  FlashMode _getNextFlashMode(FlashMode current) {
    switch (current) {
      case FlashMode.none:
        return FlashMode.auto;
      case FlashMode.auto:
        return FlashMode.on;
      case FlashMode.on:
        return FlashMode.always;
      case FlashMode.always:
        return FlashMode.none;
    }
  }

  Future<void> _takePicture(CameraState cameraState) async {
    if (_isProcessing) return;

    if (Platform.isAndroid && !(await Gal.hasAccess())) {
      await Gal.requestAccess();
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final captureRequest = await cameraState.when(
        onPhotoMode: (photoState) => photoState.takePhoto(),
      );
      final File rawImageFile =
          File((captureRequest as SingleCaptureRequest).file!.path);

      // Traitement & Sauvegarde (Délégué au Service)
      final String savedPath = await PhotoService.processAndSave(
        originalFile: rawImageFile,
        nomParcours: widget.nomParcours,
        nomMusee: widget.nomMusee,
        frameAssetPath: widget.frameAssetPath,
      );

      // Galerie
      await Gal.putImage(savedPath,
          album: 'Visite Musée/${widget.nomParcours}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Sauvegardé !"),
          backgroundColor: Colors.green,
        ));
      }
    } catch (e) {
      debugPrint("Erreur : $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Une erreur est survenue lors de la sauvegarde."),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }
}
