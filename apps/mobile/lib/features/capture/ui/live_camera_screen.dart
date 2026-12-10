import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';

import '../../../shared/widgets/scan_overlay.dart';

class LiveCameraScreen extends StatefulWidget {
  const LiveCameraScreen({super.key});
  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _opening = false;
  bool _active = true;
  bool _capturing = false;
  String? _error;
  Future<void> _release = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  Future<void> _start() async {
    if (_opening || !_active || !mounted) return;
    setState(() {
      _stop();
      _opening = true;
      _error = null;
    });
    CameraController? candidate;
    try {
      await _release;
      final cameras = await availableCameras();
      if (!mounted || !_active) return;
      if (cameras.isEmpty) {
        setState(
          () => _error = 'No camera is available. Use the gallery instead.',
        );
        return;
      }
      final back = cameras.where(
        (camera) => camera.lensDirection == CameraLensDirection.back,
      );
      candidate = CameraController(
        back.isEmpty ? cameras.first : back.first,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await candidate.initialize();
      if (!mounted || !_active) return;
      setState(() => _controller = candidate);
      candidate = null;
    } on CameraException catch (error) {
      if (mounted) {
        setState(
          () => _error = error.code.contains('Access')
              ? 'Camera access is unavailable. Enable camera permission in device settings or use the gallery.'
              : 'The camera could not start. Close other camera apps and try again.',
        );
      }
    } finally {
      await candidate?.dispose();
      if (mounted) setState(() => _opening = false);
    }
  }

  void _stop() {
    final controller = _controller;
    _controller = null;
    if (controller != null) _release = controller.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _active = false;
      setState(_stop);
    } else if (state == AppLifecycleState.resumed) {
      _active = true;
      _start();
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }
    setState(() => _capturing = true);
    try {
      final photo = await controller.takePicture();
      if (mounted) context.pop(photo);
    } on CameraException {
      if (mounted) {
        setState(
          () => _error = 'The photo could not be captured. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: const Color(0xff10372b),
      appBar: AppBar(
        backgroundColor: const Color(0xff10372b),
        foregroundColor: const Color(0xffe9f4dc),
        title: const Text('A closer look, naturally.'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 5, 18, 20),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: controller != null && controller.value.isInitialized
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: AspectRatio(
                            aspectRatio:
                                MediaQuery.orientationOf(context) ==
                                    Orientation.portrait
                                ? 1 / controller.value.aspectRatio
                                : controller.value.aspectRatio,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CameraPreview(controller),
                                const ScanOverlay(),
                              ],
                            ),
                          ),
                        )
                      : _error != null
                      ? Padding(
                          padding: const EdgeInsets.all(25),
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Color(0xffffdfa7)),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : const CircularProgressIndicator(
                          color: Color(0xffc9ef96),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xffeff6e5),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.center_focus_strong, color: Color(0xff6b8f45)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'One item in the frame. Even lighting. Hold steady.\nCapture to check image quality and freshness.',
                        style: TextStyle(
                          color: Color(0xff567143),
                          fontSize: 12,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xffc7ee90),
                  foregroundColor: const Color(0xff173c26),
                  minimumSize: const Size(double.infinity, 52),
                ),
                onPressed: controller == null || _capturing ? null : _capture,
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(_capturing ? 'Capturing…' : 'Capture & analyze'),
              ),
              if (_error != null)
                TextButton(
                  onPressed: _opening ? null : _start,
                  child: const Text(
                    'Retry camera',
                    style: TextStyle(color: Color(0xffd5efb9)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _active = false;
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }
}
