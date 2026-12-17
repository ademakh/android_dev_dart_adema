import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class WebCameraScreen extends StatefulWidget {
  const WebCameraScreen({super.key});

  @override
  State<WebCameraScreen> createState() =>
      _WebCameraScreenState();
}

class _WebCameraScreenState
    extends State<WebCameraScreen> {
  CameraController? _controller;

  String? _error;
  bool _takingPhoto = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    CameraController? controller;

    try {
      final cameras = await availableCameras();

      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() {
          _error = 'Камера не найдена';
        });

        return;
      }

      controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
      });
    } catch (error) {
      await controller?.dispose();

      if (!mounted) return;

      setState(() {
        _error = 'Не удалось открыть камеру: $error';
      });
    }
  }

  Future<void> _takePhoto() async {
    final controller = _controller;

    if (controller == null ||
        !controller.value.isInitialized ||
        _takingPhoto) {
      return;
    }

    setState(() => _takingPhoto = true);

    try {
      final photo = await controller.takePicture();

      if (!mounted) return;

      Navigator.pop(context, photo);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не удалось сделать фотографию'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _takingPhoto = false);
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Камера'),
      ),
      body: SafeArea(
        child: _error != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
            ),
          ),
        )
            : controller == null ||
            !controller.value.isInitialized
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : Column(
          children: [
            Expanded(
              child: Center(
                child: CameraPreview(
                  controller,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: FloatingActionButton.large(
                onPressed: _takingPhoto
                    ? null
                    : _takePhoto,
                child: const Icon(
                  Icons.camera_alt,
                  size: 36,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}