import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import '../widgets/templates/camera_template.dart';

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
      case FlashMode.off: return Icons.flash_off;
      case FlashMode.auto: return Icons.flash_auto;
      case FlashMode.always: return Icons.flash_on;
      case FlashMode.torch: return Icons.highlight;
      default: return Icons.flash_off;
    }
  }

  Future<void> _takePicture() async {
    if (!_controller!.value.isInitialized || _isTakingPicture) return;

    setState(() => _isTakingPicture = true);

    try {
      final XFile image = await _controller!.takePicture();
      await Gal.putImage(image.path);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Photo sauvegardée dans la Galerie ! 🖼️"),
            backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Erreur sauvegarde : $e"),
            backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isTakingPicture = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // On délègue tout l'affichage au Template
    return CameraTemplate(
      controller: _controller,
      isCameraInitialized: _isCameraInitialized,
      isTakingPicture: _isTakingPicture,
      errorMessage: _errorMessage,
      frameAssetPath: widget.frameAssetPath,
      flashIcon: _getFlashIcon(),
      onReturn: () => Navigator.pop(context),
      onToggleFlash: _onToggleFlash,
      onTakePicture: _takePicture,
      onSwitchCamera: _onSwitchCamera,
    );
  }
}