import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

final _log = Logger();

final cameraServiceProvider =
    Provider<CameraService>((ref) => CameraService());

/// ─────────────────────────────────────────
/// FACE VALIDATION RESULT
/// ─────────────────────────────────────────

class FaceValidationResult {
  final bool hasExactlyOneFace;
  final bool isCentered;
  final bool eyesOpen;
  final bool isSharp;
  final bool isStable;
  final bool headTiltOk;
  final bool allPassed;

  const FaceValidationResult({
    this.hasExactlyOneFace = false,
    this.isCentered = false,
    this.eyesOpen = false,
    this.isSharp = false,
    this.isStable = false,
    this.headTiltOk = false,
  }) : allPassed = hasExactlyOneFace &&
            isCentered &&
            eyesOpen &&
            isSharp &&
            isStable &&
            headTiltOk;
}

/// ─────────────────────────────────────────
/// CAMERA SERVICE
/// ─────────────────────────────────────────

class CameraService {
  CameraController? _controller;

  CameraController? get controller => _controller;
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  /// 🔥 IMPORTANT:
  /// If backend runs on same PC → use 127.0.0.1
  /// If different machine → use its LAN IP
  static const String _backendUrl =
      "http://127.0.0.1:8000/validate-face";

  /// ── Initialize Face Camera ──
  Future<void> initializeForFaceCapture(
      List<CameraDescription> cameras) async {
    final camera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    await _initController(camera, ResolutionPreset.medium);
  }

  /// ── Initialize Document Camera ──
  Future<void> initializeForDocumentCapture(
      List<CameraDescription> cameras) async {
    final camera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    await _initController(camera, ResolutionPreset.high);
  }

  Future<void> _initController(
      CameraDescription camera, ResolutionPreset preset) async {
    await dispose();
    _controller = CameraController(
      camera,
      preset,
      enableAudio: false,
    );
    await _controller!.initialize();
  }

  /// ─────────────────────────────────────────
  /// VALIDATE FRAME (Optimized)
  /// ─────────────────────────────────────────

  Future<FaceValidationResult> validateCurrentFrame() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const FaceValidationResult();
    }

    try {
      // Capture small JPEG frame
      final XFile file = await _controller!.takePicture();

      final bytes = await File(file.path).readAsBytes();

      // Clean up temp file immediately
      await File(file.path).delete().catchError((_) {});

      final request = http.MultipartRequest(
  "POST",
  Uri.parse(_backendUrl),
);

request.files.add(
  http.MultipartFile.fromBytes(
    "file",   // MUST match backend parameter name
    bytes,
    filename: "frame.jpg",
  ),
);

final streamed = await request.send();
final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return FaceValidationResult(
          hasExactlyOneFace: data["hasExactlyOneFace"] ?? false,
          isCentered: data["isCentered"] ?? false,
          eyesOpen: data["eyesOpen"] ?? false,
          isSharp: data["isSharp"] ?? false,
          isStable: data["isStable"] ?? false,
          headTiltOk: data["headTiltOk"] ?? false,
        );
      } else {
        _log.w("Backend error: ${response.statusCode}");
      }
    } catch (e) {
      _log.e("Validation error: $e");
    }

    return const FaceValidationResult();
  }

  /// ─────────────────────────────────────────
  /// CAPTURE FINAL HIGH-QUALITY IMAGE
  /// ─────────────────────────────────────────

  Future<String?> capturePhoto() async {
    if (_controller == null || !isInitialized) return null;

    try {
      final xFile = await _controller!.takePicture();
      final dir = await getApplicationDocumentsDirectory();

      final dest = p.join(
        dir.path,
        'face_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      await File(xFile.path).copy(dest);

      return dest;
    } catch (e) {
      _log.e('Capture error: $e');
      return null;
    }
  }

  /// ─────────────────────────────────────────
  /// DISPOSE
  /// ─────────────────────────────────────────

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}