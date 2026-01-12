import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle, ByteData;
import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../widgets/atomes/camera_bouton_rond.dart';
import '../widgets/atomes/camera_declencheur.dart';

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
      backgroundColor: Colors.black, // Les bandes noires seront noires
      body: Stack(
        children: [
          // 1. Caméra
          CameraAwesomeBuilder.custom(
            saveConfig: SaveConfig.photo(
              mirrorFrontCamera: true,
            ),
            // --- CORRECTION 1 : ON EMPÊCHE LE ZOOM À L'AFFICHAGE ---
            previewFit: CameraPreviewFit.contain,
            // -------------------------------------------------------

            sensorConfig: SensorConfig.single(
              sensor: Sensor.position(SensorPosition.back),
              // --- CORRECTION 2 : ON UTILISE LE FORMAT NATIF (PLUS LARGE) ---
              aspectRatio: CameraAspectRatios.ratio_4_3,
              // --------------------------------------------------------------
              flashMode: FlashMode.none,
            ),
            builder: (cameraState, preview) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  // A. Le Cadre
                  if (widget.frameAssetPath != null)
                    IgnorePointer(
                      child: Image.asset(
                        widget.frameAssetPath!,
                        // --- IMPORTANT : On adapte le cadre aussi ---
                        // Si tu veux que le cadre suive la vidéo "non zoomée",
                        // il faut mettre contain aussi. Sinon il sera coupé.
                        fit: BoxFit.contain,
                        cacheWidth: 400,
                      ),
                    ),

                  // B. Interface Utilisateur
                  SafeArea(
                    child: Column(
                      children: [
                        // --- HAUT : RETOUR & FLASH ---
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CameraBoutonRond(
                                icon: Icons.close,
                                onTap: () => Navigator.pop(context),
                              ),

                              StreamBuilder<FlashMode>(
                                stream: cameraState.sensorConfig.flashMode$,
                                builder: (context, snapshot) {
                                  final currentFlashMode = snapshot.data ?? FlashMode.none;

                                  return CameraBoutonRond(
                                    icon: _getFlashIcon(currentFlashMode),
                                    onTap: () {
                                      final nextMode = _getNextFlashMode(currentFlashMode);
                                      try {
                                        cameraState.sensorConfig.setFlashMode(nextMode);
                                      } catch (e) {
                                        debugPrint("Flash non supporté: $e");
                                      }
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // --- BAS : DÉCLENCHEUR & SWITCH CAMERA ---
                        Padding(
                          padding: const EdgeInsets.only(bottom: 40, left: 30, right: 30),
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
                                  icon: const Icon(Icons.cameraswitch_outlined, color: Colors.white, size: 30),
                                  onPressed: () {
                                    cameraState.switchCameraSensor();
                                    cameraState.sensorConfig.setFlashMode(FlashMode.none);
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

          // 2. Loader
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  // --- LOGIQUE FLASH ---
  IconData _getFlashIcon(FlashMode mode) {
    switch (mode) {
      case FlashMode.none: return Icons.flash_off;
      case FlashMode.on: return Icons.flash_on;
      case FlashMode.auto: return Icons.flash_auto;
      case FlashMode.always: return Icons.highlight;
    }
  }

  FlashMode _getNextFlashMode(FlashMode current) {
    switch (current) {
      case FlashMode.none: return FlashMode.auto;
      case FlashMode.auto: return FlashMode.on;
      case FlashMode.on: return FlashMode.always;
      case FlashMode.always: return FlashMode.none;
    }
  }

  // --- LOGIQUE SAUVEGARDE ---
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

      final File rawImageFile = File((captureRequest as SingleCaptureRequest).file!.path);

      if (widget.frameAssetPath != null) {
        final bytes = await rawImageFile.readAsBytes();
        img.Image? originalPhoto = img.decodeImage(bytes);

        final ByteData assetData = await rootBundle.load(widget.frameAssetPath!);
        final Uint8List assetBytes = assetData.buffer.asUint8List();
        img.Image? frameImage = img.decodeImage(assetBytes);

        if (originalPhoto != null && frameImage != null) {
          originalPhoto = img.bakeOrientation(originalPhoto);

          img.Image resizedFrame = img.copyResize(
            frameImage,
            width: originalPhoto.width,
            height: originalPhoto.height,
          );

          img.compositeImage(originalPhoto, resizedFrame);
          await rawImageFile.writeAsBytes(img.encodeJpg(originalPhoto, quality: 90));
        }
      }

      final String timestamp = DateFormat('dd-MM-yyyy-HH-mm-ss').format(DateTime.now());
      final String nomParcoursSafe = widget.nomParcours.replaceAll(RegExp(r'[^a-zA-Z0-9\-_]'), '_');
      final String nomMuseeSafe = widget.nomMusee.replaceAll(RegExp(r'[^a-zA-Z0-9\-_]'), '_');
      final String nomFichier = '$timestamp-$nomParcoursSafe-$nomMuseeSafe.jpg';
      final String albumName = 'Visite Musée/${widget.nomParcours}';

      if (Platform.isAndroid) {
        final String tempDir = (await getTemporaryDirectory()).path;
        final String newTempPath = path.join(tempDir, nomFichier);

        await rawImageFile.rename(newTempPath);
        await Gal.putImage(newTempPath, album: albumName);

      } else if (Platform.isIOS) {
        final directory = await getApplicationDocumentsDirectory();
        final String folderPath = path.join(directory.path, 'Visite Musée', widget.nomParcours);

        final Directory savedDir = Directory(folderPath);
        if (!await savedDir.exists()) {
          await savedDir.create(recursive: true);
        }

        final String newPath = path.join(folderPath, nomFichier);
        await rawImageFile.copy(newPath);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Sauvegardé dans : $albumName"),
          backgroundColor: Colors.green,
        ));
      }

    } catch (e) {
      debugPrint("Erreur lors de la prise de vue : $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Erreur : $e"),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }
}
