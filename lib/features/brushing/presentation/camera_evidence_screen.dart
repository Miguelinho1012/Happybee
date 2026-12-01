import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class CameraEvidenceResult {
  const CameraEvidenceResult({this.photo, this.failed = false});

  final XFile? photo;
  final bool failed;
}

class CameraEvidenceScreen extends StatefulWidget {
  const CameraEvidenceScreen({super.key});

  @override
  State<CameraEvidenceScreen> createState() => _CameraEvidenceScreenState();
}

class _CameraEvidenceScreenState extends State<CameraEvidenceScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  Timer? _countdownTimer;
  int _secondsUntilCapture = 4;
  bool _isOpening = false;
  bool _isCapturing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initializeCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      final controller = _controller;
      if (controller?.value.isInitialized == true) {
        _countdownTimer?.cancel();
        _controller = null;
        if (mounted) setState(() {});
        unawaited(controller!.dispose());
      }
    } else if (state == AppLifecycleState.resumed &&
        _controller == null &&
        !_isCapturing) {
      unawaited(_initializeCamera());
    }
  }

  Future<void> _initializeCamera() async {
    if (_isOpening || _controller != null) return;
    _isOpening = true;

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(
            () => _errorMessage =
                'Este dispositivo no tiene una cámara disponible.',
          );
        }
        return;
      }

      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      _controller = controller;
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _errorMessage = null);
      _startCaptureCountdown();
    } on CameraException catch (error) {
      debugPrint(
        '[HappyBee camera] Initialize failed: ${error.code} — ${error.description}',
      );
      if (!mounted) return;
      setState(() => _errorMessage = _cameraErrorMessage(error));
    } catch (error, stackTrace) {
      debugPrint('[HappyBee camera] Initialize failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(
        () => _errorMessage =
            'No se pudo iniciar la cámara. Puedes continuar sin evidencia.',
      );
    } finally {
      _isOpening = false;
    }
  }

  String _cameraErrorMessage(CameraException error) {
    if (error.code.toLowerCase().contains('denied')) {
      return 'No se concedió el permiso de cámara. La rutina continuará sin evidencia.';
    }
    return 'La cámara no está disponible. La rutina continuará sin evidencia.';
  }

  void _startCaptureCountdown() {
    _countdownTimer?.cancel();
    _secondsUntilCapture = 4;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsUntilCapture <= 1) {
        timer.cancel();
        unawaited(_takePicture());
      } else {
        setState(() => _secondsUntilCapture--);
      }
    });
  }

  Future<void> _takePicture() async {
    final controller = _controller;
    if (_isCapturing || controller == null || !controller.value.isInitialized) {
      return;
    }

    setState(() => _isCapturing = true);
    try {
      final photo = await controller.takePicture();
      if (!mounted) return;
      Navigator.of(context)
          .pop<CameraEvidenceResult>(CameraEvidenceResult(photo: photo));
    } on CameraException catch (error) {
      debugPrint(
        '[HappyBee camera] Capture failed: ${error.code} — ${error.description}',
      );
      if (!mounted) return;
      setState(() {
        _isCapturing = false;
        _errorMessage = _cameraErrorMessage(error);
      });
    } catch (error, stackTrace) {
      debugPrint('[HappyBee camera] Capture failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _isCapturing = false;
        _errorMessage =
            'No se pudo tomar la foto. Puedes continuar sin evidencia.';
      });
    }
  }

  void _continueWithoutPhoto() {
    _countdownTimer?.cancel();
    Navigator.of(context).pop<CameraEvidenceResult>(
      CameraEvidenceResult(failed: _errorMessage != null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final isCameraReady = controller != null && controller.value.isInitialized;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evidencia opcional'),
        leading: IconButton(
          tooltip: 'Continuar sin foto',
          onPressed: _isCapturing ? null : _continueWithoutPhoto,
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Text(
                'La captura se guardará de forma privada. En las pruebas, no fotografíes a menores reales.',
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: _errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : isCameraReady
                  ? CameraPreview(controller)
                  : const Center(child: CircularProgressIndicator()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Text(
                _isCapturing
                    ? 'Tomando la captura…'
                    : _errorMessage == null
                    ? 'Captura automática en $_secondsUntilCapture segundos'
                    : 'No se guardará ninguna foto.',
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: OutlinedButton.icon(
                onPressed: _isCapturing ? null : _continueWithoutPhoto,
                icon: const Icon(Icons.skip_next_rounded),
                label: const Text('Continuar sin evidencia'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
