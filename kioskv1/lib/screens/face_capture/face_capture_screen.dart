import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/services/camera_service.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/buttons.dart';
import 'package:drivepass_kiosk/widgets/kiosk_scaffold.dart';

class FaceCaptureScreen extends ConsumerStatefulWidget {
  const FaceCaptureScreen({super.key});

  @override
  ConsumerState<FaceCaptureScreen> createState() => _FaceCaptureScreenState();
}

class _FaceCaptureScreenState extends ConsumerState<FaceCaptureScreen>
    with SingleTickerProviderStateMixin {
  final _camService = CameraService();
  FaceValidationResult _validation = const FaceValidationResult();
  double _passedSeconds = 0;
  bool _captured = false;
  bool _isInitializing = true;
  String _statusText = 'Initializing camera...';
  Timer? _holdTimer;
  late AnimationController _scanCtrl;

  // Seconds face must be valid before auto-capture
  static const _holdDuration = 2.0;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    await _camService.initializeForFaceCapture(cameras);
    if (!mounted) return;
    setState(() => _isInitializing = false);
    _startDetection();
  }

  Timer? _validationTimer;
DateTime? _validSince;

void _startDetection() {
  _validationTimer?.cancel();

  _validationTimer =
      Timer.periodic(const Duration(milliseconds: 700), (timer) async {
    if (_captured || !mounted) return;

    final result = await _camService.validateCurrentFrame();

    if (!mounted) return;

    setState(() {
      _validation = result;
      _statusText = _buildStatusText(result);
    });

    if (result.allPassed) {
      _validSince ??= DateTime.now();

      final seconds =
          DateTime.now().difference(_validSince!).inSeconds;

      if (seconds >= _holdDuration) {
        _autoCapturePhoto();
      }
    } else {
      _validSince = null;
    }
  });
}

  String _buildStatusText(FaceValidationResult r) {
    if (!r.hasExactlyOneFace) return 'Looking for face...';
    if (!r.isCentered) return 'Center your face in the oval';
    if (!r.eyesOpen) return 'Please open your eyes';
    if (!r.isSharp) return 'Hold still — image blurry';
    return 'Hold still... capturing';
  }

  Future<void> _autoCapturePhoto() async {
    if (_captured) return;
    _validationTimer?.cancel();
    final path = await _camService.capturePhoto();
    if (path != null && mounted) {
      ref.read(sessionProvider.notifier).setFaceImagePath(path);
      setState(() {
        _captured = true;
        _statusText = '✅ Face captured successfully!';
      });
    }
  }

  void _restart() {
    setState(() {
      _captured = false;
      _passedSeconds = 0;
      _validation = const FaceValidationResult();
      _validationTimer?.cancel();
      _validSince = null;
      _statusText = 'Restarting...';
    });
    _startDetection();
  }

  @override
  void dispose() {
    _validationTimer?.cancel();
    _holdTimer?.cancel();
    _scanCtrl.dispose();
    _camService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KioskScaffold(
      currentStep: 1,
      footer: KioskFooter(
        leading: SecondaryButton(
          label: '← Back',
          onPressed: () => context.go(AppRoutes.language),
        ),
        trailing: PrimaryButton(
          label: 'Next →',
          onPressed: _captured ? () => context.go(AppRoutes.faceReview) : null,
        ),
      ),
      body: Row(
        children: [
          // ── Camera viewport ──
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'POSITION YOUR FACE IN THE FRAME',
                  style: TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 20, letterSpacing: 2, color: AppTheme.textBright,
                  ),
                ),
                const SizedBox(height: 20),
                _buildViewport(),
                const SizedBox(height: 16),
                _buildProgressBar(),
              ],
            ),
          ),
          // ── Checklist ──
          SizedBox(
            width: 340,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: _buildChecklist(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewport() {
    return Container(
      width: 380, height: 420,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Camera preview
            if (!_isInitializing && _camService.isInitialized)
              CameraPreview(_camService.controller!)
            else
              const Center(child: CircularProgressIndicator(color: AppTheme.accentPrime)),

            // Oval mask overlay
            CustomPaint(
              painter: _OvalOverlayPainter(
                valid: _captured || _validation.allPassed,
              ),
            ),

            // Scanline
            if (!_captured)
              AnimatedBuilder(
                animation: _scanCtrl,
                builder: (_, __) => Positioned(
                  top: (0.1 + _scanCtrl.value * 0.8) * 420,
                  left: 0, right: 0,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppTheme.accentPrime.withOpacity(0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // Corner brackets
            ..._corners(_captured ? AppTheme.accentSuccess : AppTheme.accentPrime),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_passedSeconds / _holdDuration).clamp(0.0, 1.0);
    return SizedBox(
      width: 380,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _statusText,
            style: const TextStyle(fontSize: 13, color: AppTheme.textDim),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: _captured ? 1.0 : progress,
            backgroundColor: AppTheme.bgElevated,
            valueColor: AlwaysStoppedAnimation(
              _captured ? AppTheme.accentSuccess : AppTheme.accentPrime,
            ),
            borderRadius: BorderRadius.circular(2),
            minHeight: 4,
          ),
        ],
      ),
    );
  }

  Widget _buildChecklist() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'FACE CHECKLIST',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 20, letterSpacing: 2, color: AppTheme.textBright,
          ),
        ),
        const SizedBox(height: 20),
        _CheckItem(label: 'Good lighting detected', passed: true),
        _CheckItem(label: 'Single face in frame', passed: _validation.hasExactlyOneFace),
        _CheckItem(label: 'Face centered in oval', passed: _validation.isCentered),
        _CheckItem(label: 'Eyes open & visible', passed: _validation.eyesOpen),
        _CheckItem(label: 'Image sharp & clear', passed: _validation.isSharp),
        _CheckItem(label: 'Hold still', passed: _validation.isStable),
        const SizedBox(height: 24),
        if (!_captured)
          SecondaryButton(label: '↺ Restart', onPressed: _restart),
      ],
    );
  }
}

// ── Supporting widgets ──────────────────────────────────────────────────────

class _CheckItem extends StatelessWidget {
  final String label;
  final bool passed;

  const _CheckItem({required this.label, required this.passed});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard.withOpacity(0.6),
        border: Border(
          left: BorderSide(
            color: passed ? AppTheme.accentSuccess : AppTheme.borderSubtle,
            width: 2,
          ),
        ),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: passed ? AppTheme.textBright : AppTheme.textMid,
        ),
      ),
    );
  }
}

class _OvalOverlayPainter extends CustomPainter {
  final bool valid;
  _OvalOverlayPainter({required this.valid});

  @override
  void paint(Canvas canvas, Size size) {
    final ovalW = size.width * 0.52;
    final ovalH = size.height * 0.62;
    final ovalRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: ovalW, height: ovalH,
    );

    // Darken outside oval
    final outside = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(ovalRect)
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      outside,
      Paint()..color = Colors.black.withOpacity(0.45),
    );

    // Oval border
    canvas.drawOval(
      ovalRect,
      Paint()
        ..color = valid ? AppTheme.accentSuccess : AppTheme.accentPrime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_OvalOverlayPainter old) => old.valid != valid;
}

List<Widget> _corners(Color color) => [
  Positioned(
    top: 16, left: 16,
    child: _Corner(color: color, top: true, left: true),
  ),
  Positioned(
    top: 16, right: 16,
    child: _Corner(color: color, top: true, left: false),
  ),
  Positioned(
    bottom: 16, left: 16,
    child: _Corner(color: color, top: false, left: true),
  ),
  Positioned(
    bottom: 16, right: 16,
    child: _Corner(color: color, top: false, left: false),
  ),
];

class _Corner extends StatelessWidget {
  final Color color;
  final bool top, left;
  const _Corner({required this.color, required this.top, required this.left});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24, height: 24,
      decoration: BoxDecoration(
        border: Border(
          top: top ? BorderSide(color: color, width: 2) : BorderSide.none,
          bottom: !top ? BorderSide(color: color, width: 2) : BorderSide.none,
          left: left ? BorderSide(color: color, width: 2) : BorderSide.none,
          right: !left ? BorderSide(color: color, width: 2) : BorderSide.none,
        ),
        borderRadius: BorderRadius.only(
          topLeft: top && left ? const Radius.circular(4) : Radius.zero,
          topRight: top && !left ? const Radius.circular(4) : Radius.zero,
          bottomLeft: !top && left ? const Radius.circular(4) : Radius.zero,
          bottomRight: !top && !left ? const Radius.circular(4) : Radius.zero,
        ),
      ),
    );
  }
}
