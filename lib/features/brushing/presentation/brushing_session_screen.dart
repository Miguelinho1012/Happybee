import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../data/evidence_storage_service.dart';
import '../../children/data/child_profile.dart';
import '../data/brushing_session_service.dart';
import 'camera_evidence_screen.dart';

class BrushingSessionScreen extends StatefulWidget {
  const BrushingSessionScreen({
    super.key,
    required this.profile,
    this.cameraConsent = false,
  });

  final ChildProfile profile;
  final bool cameraConsent;

  @override
  State<BrushingSessionScreen> createState() => _BrushingSessionScreenState();
}

class _BrushingSessionScreenState extends State<BrushingSessionScreen>
    with WidgetsBindingObserver {
  static const _targetSeconds = 120;
  static const _zoneTitles = [
    'Arriba · por fuera',
    'Arriba · por dentro',
    'Abajo · por fuera',
    'Abajo · por dentro',
  ];
  static const _zoneInstructions = [
    'Inclina el cepillo hacia la encía y barre suavemente desde la encía hacia el borde de cada diente.',
    'Cepilla la cara interior de los dientes superiores con movimientos cortos y de barrido.',
    'Pasa el cepillo por la cara exterior de los dientes inferiores, desde la encía hacia el borde.',
    'Cepilla la cara interior de los dientes inferiores. Ve diente por diente, sin apurarte.',
  ];

  late final DateTime _startedAt;
  late final String _sessionId;
  late final BrushingSessionService _sessionService;
  late final int? _cameraTriggerSecond;
  Timer? _ticker;
  XFile? _capturedPhoto;
  DateTime? _finishedAt;
  int? _finalDurationSeconds;
  bool _cameraAttempted = false;
  bool _cameraPageOpen = false;
  bool _isForeground = true;
  bool _isSaving = false;
  bool _isSaved = false;
  String? _saveError;
  String? _evidenceMessage;
  String _evidenceStatus = 'sin_evidencia';

  @override
  void initState() {
    super.initState();
    _sessionService = BrushingSessionService();
    _startedAt = DateTime.now();
    _sessionId = _sessionService.createSessionId(widget.profile.id);
    _cameraTriggerSecond = widget.cameraConsent
        ? Random().nextInt(61) + 25
        : null;
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground) _refresh();
  }

  int get _elapsedSeconds => DateTime.now()
      .difference(_startedAt)
      .inSeconds
      .clamp(0, _targetSeconds)
      .toInt();

  int get _shownElapsedSeconds => _finalDurationSeconds ?? _elapsedSeconds;

  int get _remainingSeconds =>
      (_targetSeconds - _shownElapsedSeconds).clamp(0, _targetSeconds).toInt();

  void _refresh() {
    if (!mounted || _finishedAt != null || _isSaving || _isSaved) return;
    if (widget.cameraConsent &&
        !_cameraAttempted &&
        _isForeground &&
        _elapsedSeconds >= _cameraTriggerSecond!) {
      _cameraAttempted = true;
      setState(() => _cameraPageOpen = true);
      unawaited(_openCameraEvidence());
    }
    if (_elapsedSeconds >= _targetSeconds) {
      if (!_cameraPageOpen) unawaited(_finishSession());
      return;
    }
    setState(() {});
  }

  Future<void> _openCameraEvidence() async {
    CameraEvidenceResult? result;
    try {
      result = await Navigator.of(context).push<CameraEvidenceResult>(
        MaterialPageRoute<CameraEvidenceResult>(
          builder: (_) => const CameraEvidenceScreen(),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint(
        '[HappyBee camera] Could not open evidence screen: $error\n$stackTrace',
      );
      result = const CameraEvidenceResult(failed: true);
    }

    if (!mounted) return;
    setState(() {
      _cameraPageOpen = false;
      _capturedPhoto = result?.photo;
      if (result?.failed == true) _evidenceStatus = 'fallida';
    });
    _refresh();
  }

  Future<void> _finishSession() async {
    if (_isSaving || _isSaved) return;

    _finishedAt ??= DateTime.now();
    _finalDurationSeconds ??= _elapsedSeconds;
    _ticker?.cancel();
    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    try {
      final duration = _finalDurationSeconds!;
      await _sessionService.saveSession(
        sessionId: _sessionId,
        childId: widget.profile.id,
        startedAt: _startedAt,
        endedAt: _finishedAt!,
        durationSeconds: duration,
        status: duration >= _targetSeconds ? 'completada' : 'incompleta',
        evidenceStatus: _capturedPhoto == null ? _evidenceStatus : 'pendiente',
      );
      final photo = _capturedPhoto;
      if (photo != null) await _uploadCapturedPhoto(photo);
      if (!mounted) return;
      setState(() => _isSaved = true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saveError = 'No se confirmó el guardado. Puedes reintentarlo sin crear otra sesión.';
      });
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _uploadCapturedPhoto(XFile photo) async {
    String? uploadedPath;
    try {
      uploadedPath = await EvidenceStorageService().uploadEvidence(
        localFilePath: photo.path,
        childId: widget.profile.id,
        sessionId: _sessionId,
      );
      await _sessionService.updateEvidence(
        childId: widget.profile.id,
        sessionId: _sessionId,
        evidenceStatus: 'disponible',
        evidencePath: uploadedPath,
      );
      _evidenceStatus = 'disponible';
    } catch (error, stackTrace) {
      debugPrint('[HappyBee storage] Upload failed: $error\n$stackTrace');
      if (uploadedPath != null) {
        try {
          await EvidenceStorageService().deleteEvidence(uploadedPath);
        } catch (_) {}
      }
      _evidenceStatus = 'fallida';
      _evidenceMessage = 'La rutina se guardó, pero no se pudo subir la foto a Firebase Storage. Puedes continuar sin evidencia.';
      try {
        await _sessionService.updateEvidence(
          childId: widget.profile.id,
          sessionId: _sessionId,
          evidenceStatus: 'fallida',
        );
      } catch (_) {}
    } finally {
      try {
        await File(photo.path).delete();
      } catch (_) {}
      _capturedPhoto = null;
    }
  }

  String _formatClock(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainder.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = _shownElapsedSeconds;
    final zoneIndex = (elapsed ~/ 30).clamp(0, 3).toInt();
    final isComplete = (_finalDurationSeconds ?? elapsed) >= _targetSeconds;

    return PopScope<Object?>(
      canPop: _isSaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSaved && !_isSaving) {
          unawaited(_finishSession());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text('Cepillado de ${widget.profile.name}'),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isSaved
                          ? (isComplete
                                ? '¡Rutina completada!'
                                : 'Sesión guardada')
                          : 'Zona ${zoneIndex + 1} de 4',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isSaved
                          ? (isComplete
                                ? '¡Muy bien! Completaron los dos minutos.'
                                : 'La rutina quedó registrada como incompleta.')
                          : _zoneTitles[zoneIndex],
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text(
                        _formatClock(_remainingSeconds),
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: elapsed / _targetSeconds,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.teal,
                      backgroundColor: AppColors.honey.withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 28),
                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.brush_rounded,
                              size: 44,
                              color: AppColors.teal,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Movimiento de barrido',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _zoneInstructions[zoneIndex],
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_saveError != null) ...[
                      Text(
                        _saveError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_evidenceMessage != null) ...[
                      Text(
                        _evidenceMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton(
                      onPressed: _isSaving
                          ? null
                          : _isSaved
                          ? () => Navigator.of(context).pop()
                          : _finishSession,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _isSaved
                                  ? 'Volver al panel'
                                  : _saveError == null
                                  ? 'Terminar sesión'
                                  : 'Reintentar guardado',
                            ),
                    ),
                    if (!_isSaved && _saveError == null) ...[
                      const SizedBox(height: 10),
                      const Text(
                        'Si terminas antes, guardaremos el tiempo real como sesión incompleta.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
