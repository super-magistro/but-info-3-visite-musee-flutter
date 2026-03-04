import 'dart:async';
import 'dart:io';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';

// Tes imports métiers
import 'package:visite_musee/domain/models/photo_service.dart';
import 'package:visite_musee/domain/models/cadre_storage_service.dart'; // N'oublie pas d'importer ton nouveau service SharedPreferences

// Tes imports UI
import '../widgets/atomes/camera_bouton_rond.dart';
import '../widgets/atomes/camera_declencheur.dart';
import '../widgets/molecules/bouton_retour.dart';
import '../widgets/molecules/selecteur_cadres_vertical.dart'; // Le nouveau sélecteur

class CameraScreen extends StatefulWidget {
  final String? frameAssetPath; // Le cadre fraîchement gagné (s'il y en a un)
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
  String? _cadreActuel;
  List<String> _tousLesCadres = []; // Historique des cadres débloqués

  @override
  void initState() {
    super.initState();
    // RÈGLE DE GESTION : Sélection par défaut si on vient de gagner un cadre
    _cadreActuel = widget.frameAssetPath;

    // Chargement autonome de l'historique
    _chargerCadres();
  }

  Future<void> _chargerCadres() async {
    final cadres = await CadreStorageService.getTousLesCadresDebloques();

    // Sécurité : si on vient de gagner un cadre, on l'ajoute visuellement même si la DB est lente
    if (widget.frameAssetPath != null && !cadres.contains(widget.frameAssetPath)) {
      cadres.add(widget.frameAssetPath!);
    }

    if (mounted) {
      setState(() {
        _tousLesCadres = cadres;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // La liste envoyée au sélecteur : null (pour l'option sans cadre) + l'historique
    final List<String?> optionsCadres = [null, ..._tousLesCadres];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // --- FLUX CAMÉRA ---
          CameraAwesomeBuilder.custom(
            saveConfig: SaveConfig.photo(mirrorFrontCamera: true),
            previewFit: CameraPreviewFit.contain,
            sensorConfig: SensorConfig.single(
              sensor: Sensor.position(SensorPosition.back),
              aspectRatio: CameraAspectRatios.ratio_4_3,
              flashMode: FlashMode.none,
            ),
            builder: (cameraState, preview) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  // L'OVERLAY DU CADRE (Protégé contre les crashs car on vérifie != null)
                  if (_cadreActuel != null)
                    IgnorePointer(
                      child: Image.asset(
                        _cadreActuel!,
                        fit: BoxFit.contain,
                        cacheWidth: 400, // Optimisation mémoire importante
                      ),
                    ),

                  SafeArea(
                    child: Column(
                      children: [
                        // HEADER : Retour & Flash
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

                        // BARRE DU BAS : Sélecteur, Bouton Photo, Switch
                        Padding(
                          padding: const EdgeInsets.only(
                              bottom: 30, left: 20, right: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // 1. GAUCHE : SÉLECTEUR VERTICAL
                              if (_tousLesCadres.isNotEmpty)
                                SelecteurCadresVertical(
                                  frames: optionsCadres,
                                  initialFrame: _cadreActuel,
                                  onFrameSelected: (nouveauCadre) {
                                    setState(() {
                                      _cadreActuel = nouveauCadre;
                                    });
                                  },
                                )
                              else
                                const SizedBox(width: 60), // Placeholder pour garder le bouton centré

                              // 2. CENTRE : DÉCLENCHEUR
                              CameraDeclencheur(
                                isTakingPicture: _isProcessing,
                                onPressed: () => _takePicture(cameraState),
                              ),

                              // 3. DROITE : SWITCH CAMÉRA
                              Container(
                                width: 60, // Pour faire une symétrie parfaite avec le sélecteur
                                alignment: Alignment.centerRight,
                                child: Container(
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

          // --- LOADER GLOBAL ---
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

  // --- FONCTIONS UTILITAIRES ---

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

      // Traitement & Sauvegarde avec le cadre ACTUEL
      final String savedPath = await PhotoService.processAndSave(
        originalFile: rawImageFile,
        nomParcours: widget.nomParcours,
        nomMusee: widget.nomMusee,
        frameAssetPath: _cadreActuel, // <-- Magic happens here
      );

      // Galerie
      await Gal.putImage(savedPath,
          album: 'Visite Musée/${widget.nomParcours}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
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
