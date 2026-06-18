import 'dart:developer';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:wheelsy_version1_app/Core/helper/model_helper_files/yolo_detection.dart';

import 'camera_stream_manager.dart';

class MyCameraPage extends StatefulWidget {
  const MyCameraPage({super.key});
  @override
  State<MyCameraPage> createState() => _MyCameraPageState();
}

class _MyCameraPageState extends State<MyCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  CameraStreamManager? _streamManager;

  bool _isReady = false;

  List<YoloDetection> _detections = [];
  Size _imageSize = Size.zero;

  // ── FIX 1: نستخدم flag واحد واضح بدل _isDisposed المُربِك ──────────────
  bool _setupInProgress = false;

  @override
  void initState() {
    super.initState();
    // ── FIX 2: نسجّل observer لمعالجة app lifecycle (background/foreground) ─
    WidgetsBinding.instance.addObserver(this);
    _setup();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // ── FIX 3: نوقف الكاميرا لما التطبيق يروح background ──────────────────
    if (_controller == null || !_controller!.value.isInitialized) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _stopStreaming();
    } else if (state == AppLifecycleState.resumed) {
      _setup();
    }
  }

  Future<void> _setup() async {
    // ── FIX 4: نمنع تشغيل setup أكتر من مرة في نفس الوقت ─────────────────
    if (_setupInProgress) return;
    _setupInProgress = true;

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        debugPrint('[Setup] No cameras found!');
        return;
      }

      // ── FIX 5: نعمل dispose للـ controller القديم أولاً بشكل صحيح ─────────
      // لازم نوقف الـ stream الأول عشان نتجنب خطأ CameraX
      await _stopStreaming();

      // ── FIX 6: نضيف delay بسيط بعد dispose عشان native side يهدى ──────────
      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;

      final controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      // ── FIX 7: نعمل initialize في try-catch منفصل ──────────────────────────
      try {
        await controller.initialize();
      } catch (e) {
        debugPrint('[Setup] Camera initialize failed: $e');
        await controller.dispose();
        return;
      }

      if (!mounted) {
        await controller.dispose();
        return;
      }

      final streamManager = CameraStreamManager(
        onObjectsDetected: (detections, imageSize) {
          if (!mounted) return;

          if (detections.isNotEmpty) {
            debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
            debugPrint('🎯 YOLO DETECTED ${detections.length} object(s):');
            for (int i = 0; i < detections.length; i++) {
              final d = detections[i];
              final conf = (d.confidence * 100).toStringAsFixed(1);
              final box = d.boundingBox;
              debugPrint(
                '  [${i + 1}] ${d.label.padRight(15)} | conf: $conf% '
                '| box: (${box.left.toStringAsFixed(0)}, ${box.top.toStringAsFixed(0)}) '
                '→ (${box.right.toStringAsFixed(0)}, ${box.bottom.toStringAsFixed(0)})',
              );
            }
            debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
          } else {
            debugPrint('🔍 YOLO: No objects detected');
          }

          setState(() {
            _detections = detections;
            _imageSize = imageSize;
          });
        },
      );
      // streamManager.register(DetectionMode.yolo, yoloManager);

      await streamManager.start(controller);

      if (!mounted) {
        await streamManager.dispose();
        await controller.dispose();
        return;
      }
      log('check detection: setup called');
      setState(() {
        _controller = controller;
        _streamManager = streamManager;
        _isReady = true;
      });
    } catch (e, st) {
      debugPrint('[Setup] Error: $e\n$st');
    } finally {
      _setupInProgress = false;
    }
  }

  // ── FIX 8: دالة إيقاف منفصلة وواضحة ────────────────────────────────────
  Future<void> _stopStreaming() async {
    if (!mounted) return;
    log('check detection: stop called');

    setState(() => _isReady = false);

    final controller = _controller;
    final streamManager = _streamManager;

    _controller = null;
    _streamManager = null;
    _detections = [];

    try {
      if (controller != null && controller.value.isInitialized) {
        await streamManager?.stop(controller);
      }
    } catch (e) {
      debugPrint('[Cleanup] Stop stream error: $e');
    }

    try {
      await streamManager?.dispose();
    } catch (e) {
      debugPrint('[Cleanup] StreamManager dispose error: $e');
    }

    try {
      await controller?.dispose();
    } catch (e) {
      debugPrint('[Cleanup] Controller dispose error: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopStreaming();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady || _controller == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text(
                'جاري تحميل الكاميرا والنموذج...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_controller!),

          if (_detections.isNotEmpty && _imageSize != Size.zero)
            LayoutBuilder(
              builder: (context, constraints) {
                return CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: _DetectionPainter(
                    detections: _detections,
                    imageSize: _imageSize,
                    previewAspectRatio: _controller!.value.aspectRatio,
                  ),
                );
              },
            ),

          Positioned(
            top: 48,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'كشف: ${_detections.length} كائن',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Detection Painter (unchanged - it was fine)
// ─────────────────────────────────────────────────────────────────────────────

class _DetectionPainter extends CustomPainter {
  final List<YoloDetection> detections;
  final Size imageSize;
  final double previewAspectRatio;

  _DetectionPainter({
    required this.detections,
    required this.imageSize,
    required this.previewAspectRatio,
  });

  @override
  void paint(Canvas canvas, Size screenSize) {
    final double imgW = imageSize.width;
    final double imgH = imageSize.height;
    final double scrW = screenSize.width;
    final double scrH = screenSize.height;

    final double imgAspect = imgW / imgH;
    final double scrAspect = scrW / scrH;

    double scaleX, scaleY, offsetX = 0, offsetY = 0;

    if (imgAspect > scrAspect) {
      scaleY = scrH / imgH;
      scaleX = scaleY;
      offsetX = (scrW - imgW * scaleX) / 2;
    } else {
      scaleX = scrW / imgW;
      scaleY = scaleX;
      offsetY = (scrH - imgH * scaleY) / 2;
    }

    final Paint boxPaint = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final Paint bgPaint = Paint()..color = Colors.black.withOpacity(0.6);

    for (final det in detections) {
      final Rect screenBox = Rect.fromLTRB(
        det.boundingBox.left * scaleX + offsetX,
        det.boundingBox.top * scaleY + offsetY,
        det.boundingBox.right * scaleX + offsetX,
        det.boundingBox.bottom * scaleY + offsetY,
      );

      canvas.drawRect(screenBox, boxPaint);

      final String label =
          '${det.label} ${(det.confidence * 100).toStringAsFixed(0)}%';

      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final double labelTop = (screenBox.top - tp.height - 4).clamp(0.0, scrH);

      final Rect labelBg = Rect.fromLTWH(
        screenBox.left,
        labelTop,
        tp.width + 8,
        tp.height + 4,
      );

      canvas.drawRect(labelBg, bgPaint);
      tp.paint(canvas, Offset(screenBox.left + 4, labelTop + 2));
    }
  }

  @override
  bool shouldRepaint(_DetectionPainter old) =>
      old.detections != detections || old.imageSize != imageSize;
}
