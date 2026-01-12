import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart'; // Package pour la galerie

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
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  FlashMode _flashMode = FlashMode.off;
  bool _isCameraInitialized = false;
  String? _errorMessage;

  // --- NOUVEAU : Variable pour empêcher le double-clic (Crash Fix) ---
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    _initCameras();
  }

  Future<void> _initCameras() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      try {
        _selectedCameraIndex = _cameras.indexOf(_cameras.firstWhere(
                (c) => c.lensDirection == CameraLensDirection.back,
            orElse: () => _cameras.first));
      } catch (_) {
        _selectedCameraIndex = 0;
      }
      _initController(_cameras[_selectedCameraIndex]);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    }
  }

  Future<void> _initController(CameraDescription cameraDescription) async {
    if (_controller != null) await _controller!.dispose();
    _controller = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await _controller!.initialize();
      await _controller!.setFlashMode(_flashMode);
      if (mounted) setState(() => _isCameraInitialized = true);
    } catch (_) {}
  }

  void _onSwitchCamera() {
    if (_cameras.length < 2) return;
    setState(() {
      _isCameraInitialized = false;
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    });
    _initController(_cameras[_selectedCameraIndex]);
  }

  void _onToggleFlash() async {
    if (_controller == null) return;
    FlashMode newMode = _flashMode == FlashMode.off
        ? FlashMode.auto
        : (_flashMode == FlashMode.auto ? FlashMode.always : FlashMode.off);
    try {
      await _controller!.setFlashMode(newMode);
      setState(() => _flashMode = newMode);
    } catch (_) {}
  }

  IconData _getFlashIcon() {
    switch (_flashMode) {
      case FlashMode.off:
        return Icons.flash_off;
      case FlashMode.auto:
        return Icons.flash_auto;
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.torch:
        return Icons.highlight;
      default:
        return Icons.flash_off;
    }
  }

  // --- FONCTION DE PRISE DE PHOTO SÉCURISÉE ---
  Future<void> _takePicture() async {
    // 1. Sécurité : On bloque si le contrôleur n'est pas prêt OU si une photo est déjà en cours
    if (!_controller!.value.isInitialized || _isTakingPicture) {
      return;
    }

    // 2. On active le verrou
    setState(() {
      _isTakingPicture = true;
    });

    try {
      // 3. Prendre la photo
      final XFile image = await _controller!.takePicture();

      // 4. Sauvegarder dans la Galerie
      await Gal.putImage(image.path);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Photo sauvegardée dans la Galerie ! 🖼️"),
            backgroundColor: Colors.green));
      }
    } catch (e) {
      // Gestion des erreurs
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Erreur sauvegarde : $e"),
            backgroundColor: Colors.red));
      }
    } finally {
      // 5. IMPORTANT : On déverrouille le bouton quoi qu'il arrive
      if (mounted) {
        setState(() {
          _isTakingPicture = false;
        });
      }
    }
  }
  // ---------------------------------

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Scaffold(
          backgroundColor: Colors.black,
          body: Center(
              child: Text(_errorMessage!,
                  style: const TextStyle(color: Colors.white))));
    }
    if (!_isCameraInitialized || _controller == null) {
      return const Scaffold(
          backgroundColor: Colors.black,
          body: Center(child: CircularProgressIndicator()));
    }

    // Calcul pour l'effet "Cover" (éviter l'étirement)
    final size = MediaQuery.of(context).size;
    final deviceRatio = size.width / size.height;
    final scale = 1 / (_controller!.value.aspectRatio * deviceRatio);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // A. Vue Caméra (Zoomée pour remplir l'écran)
          Center(
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topCenter,
              child: CameraPreview(_controller!),
            ),
          ),

          // B. Le Cadre (Affichage par-dessus)
          if (widget.frameAssetPath != null)
            IgnorePointer(
              child: Image.asset(
                widget.frameAssetPath!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),

          // C. Bouton Retour (Haut Gauche)
          Positioned(
            top: 50,
            left: 20,
            child: Container(
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: Colors.white),
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.black, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // D. Bouton Flash (Haut Droite)
          Positioned(
            top: 50,
            right: 20,
            child: Container(
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: Colors.white),
              child: IconButton(
                icon: Icon(_getFlashIcon(), color: Colors.black, size: 28),
                onPressed: _onToggleFlash,
              ),
            ),
          ),

          // E. Contrôles du bas
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40.0, left: 20, right: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 48), // Espaceur pour équilibrer

                  // Bouton Déclencheur
                  FloatingActionButton.large(
                    backgroundColor: Colors.white,
                    shape: const CircleBorder(),
                    onPressed: _takePicture, // Appelle la fonction sécurisée
                    child: _isTakingPicture
                        ? const CircularProgressIndicator(color: Colors.black) // Feedback visuel
                        : const Icon(Icons.camera_alt, color: Colors.black),
                  ),

                  // Bouton Switch Caméra
                  IconButton(
                    icon: const Icon(Icons.flip_camera_ios,
                        color: Colors.white, size: 32),
                    onPressed: _onSwitchCamera,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}