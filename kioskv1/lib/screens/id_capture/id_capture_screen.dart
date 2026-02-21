import 'dart:async';
import 'package:camera/camera.dart';
import 'package:drivepass_kiosk/widgets/corner_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/services/camera_service.dart';
import 'package:drivepass_kiosk/services/ocr_service.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/buttons.dart';
import 'package:drivepass_kiosk/widgets/kiosk_scaffold.dart';
import 'package:drivepass_kiosk/screens/face_capture/face_capture_screen.dart'
    show _Corner, _corners;

class IdCaptureScreen extends ConsumerStatefulWidget {
  const IdCaptureScreen({super.key});

  @override
  ConsumerState<IdCaptureScreen> createState() => _IdCaptureScreenState();
}

class _IdCaptureScreenState extends ConsumerState<IdCaptureScreen>
    with SingleTickerProviderStateMixin {
  final _camService = CameraService();
  final _ocrService = OcrService();
  bool _isInitializing = true;
  bool _captured = false;
  bool _isProcessing = false;
  String _statusText = 'Initializing camera...';
  double _detProgress = 0;
  late AnimationController _scanCtrl;

  // Simulated document detection states
  bool _docInFrame = false;
  bool _docFlat = false;
  bool _noGlare = false;
  bool _textSharp = false;

  Timer? _detTimer;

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
    await _camService.initializeForDocumentCapture(cameras);
    if (!mounted) return;
    setState(() { _isInitializing = false; });
    _startDetection();
  }

  void _startDetection() {
    // In production: use edge detection on camera frames.
    // Here we simulate progressive detection for demo.
    _detTimer?.cancel();
    _detProgress = 0;
    _docInFrame = _docFlat = _noGlare = _textSharp = false;
    _detTimer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        _detProgress = (_detProgress + 1.5).clamp(0, 100);
        if (_detProgress > 20) { _docInFrame = true; _statusText = 'Card detected — checking alignment...'; }
        if (_detProgress > 45) { _docFlat = true; }
        if (_detProgress > 65) { _noGlare = true; _statusText = 'Reading document data...'; }
        if (_detProgress > 85) { _textSharp = true; }
        if (_detProgress >= 100) {
          t.cancel();
          _onDetectionComplete();
        }
      });
    });
  }

  Future<void> _onDetectionComplete() async {
    setState(() { _isProcessing = true; });
    final path = await _camService.capturePhoto();
    if (path != null && mounted) {
      ref.read(sessionProvider.notifier).setIdImagePath(path);

      // Run OCR
      final ocr = await _ocrService.extractFromImage(path);
      if (ocr != null) {
        ref.read(sessionProvider.notifier).setOcrData(ocr);
      }

      setState(() {
        _captured = true;
        _isProcessing = false;
        _statusText = '✅ Document captured & OCR complete!';
      });
    }
  }

  void _restart() {
    _detTimer?.cancel();
    setState(() {
      _captured = false;
      _detProgress = 0;
      _docInFrame = _docFlat = _noGlare = _textSharp = false;
      _statusText = 'Restarting...';
    });
    _startDetection();
  }

  @override
  void dispose() {
    _detTimer?.cancel();
    _scanCtrl.dispose();
    _camService.dispose();
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KioskScaffold(
      currentStep: 2,
      footer: KioskFooter(
        leading: SecondaryButton(
          label: '← Back',
          onPressed: () => context.go(AppRoutes.faceReview),
        ),
        trailing: PrimaryButton(
          label: 'Next →',
          onPressed: _captured && !_isProcessing
              ? () => context.go(AppRoutes.ocrReview)
              : null,
          isLoading: _isProcessing,
        ),
      ),
      body: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'PLACE ID CARD FLAT UNDER CAMERA',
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
      width: 460, height: 300,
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
            if (!_isInitializing && _camService.isInitialized)
              CameraPreview(_camService.controller!)
            else
              const Center(child: CircularProgressIndicator(
                  color: AppTheme.accentGold)),
            // Document frame overlay
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 340, height: 220,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _captured
                        ? AppTheme.accentSuccess
                        : AppTheme.accentGold,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: (_captured
                              ? AppTheme.accentSuccess
                              : AppTheme.accentGold)
                          .withOpacity(0.3),
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),
            ),
            // Darken outside
            CustomPaint(painter: _DocOverlayPainter(captured: _captured)),
            // Scan line
            if (!_captured)
              AnimatedBuilder(
                animation: _scanCtrl,
                builder: (_, __) => Positioned(
                  top: (0.1 + _scanCtrl.value * 0.8) * 300,
                  left: 0, right: 0,
                  child: Container(
                    height: 2,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppTheme.accentGold,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ...buildCorners(_captured ? AppTheme.accentSuccess : AppTheme.accentGold),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return SizedBox(
      width: 460,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _statusText,
            style: const TextStyle(fontSize: 13, color: AppTheme.textDim),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: _detProgress / 100,
            backgroundColor: AppTheme.bgElevated,
            valueColor: AlwaysStoppedAnimation(
              _captured ? AppTheme.accentSuccess : AppTheme.accentGold,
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
          'REQUIREMENTS',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 20, letterSpacing: 2, color: AppTheme.textBright,
          ),
        ),
        const SizedBox(height: 20),
        _IdCheckItem(label: 'Valid ID / Passport', passed: true),
        _IdCheckItem(label: 'Card fully in frame', passed: _docInFrame),
        _IdCheckItem(label: 'Card flat, no tilt', passed: _docFlat),
        _IdCheckItem(label: 'No glare on card', passed: _noGlare),
        _IdCheckItem(label: 'Text clearly readable', passed: _textSharp),
        const SizedBox(height: 24),
        const Text(
          'ACCEPTED DOCUMENTS',
          style: TextStyle(
            fontSize: 10, letterSpacing: 2,
            color: AppTheme.textDim, fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          '• National ID Card\n• Passport\n• Existing License',
          style: TextStyle(
            fontSize: 13, color: AppTheme.textMid, height: 2,
          ),
        ),
        const SizedBox(height: 24),
        if (!_captured)
          SecondaryButton(label: '↺ Restart', onPressed: _restart),
      ],
    );
  }
}

class _IdCheckItem extends StatelessWidget {
  final String label;
  final bool passed;
  const _IdCheckItem({required this.label, required this.passed});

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
      child: Text(label,
          style: TextStyle(
            fontSize: 13,
            color: passed ? AppTheme.textBright : AppTheme.textMid,
          )),
    );
  }
}

class _DocOverlayPainter extends CustomPainter {
  final bool captured;
  const _DocOverlayPainter({required this.captured});

  @override
  void paint(Canvas canvas, Size size) {
    final cardRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 340, height: 220,
    );
    final outer = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(cardRect, const Radius.circular(8)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(outer, Paint()..color = Colors.black.withOpacity(0.4));
  }

  @override
  bool shouldRepaint(_DocOverlayPainter old) => old.captured != captured;
}
