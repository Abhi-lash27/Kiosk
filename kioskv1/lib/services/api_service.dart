import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:drivepass_kiosk/models/session_model.dart';

final _log = Logger();

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class SubmissionResult {
  final bool success;
  final String? referenceId;
  final String? errorMessage;

  const SubmissionResult.success(this.referenceId)
      : success = true, errorMessage = null;
  const SubmissionResult.failure(this.errorMessage)
      : success = false, referenceId = null;
}

class ApiService {
  late final Dio _dio;

  /// Replace with your actual backend base URL
  static const String _baseUrl = 'https://api.yourbackend.com/v1';

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: true,
      logPrint: (obj) => _log.d(obj),
    ));
  }

  Future<SubmissionResult> submitApplication({
    required SessionModel session,
    required String deviceId,
  }) async {
    try {
      // Encode images as base64
      final faceBase64 = session.faceImagePath != null
          ? base64Encode(await File(session.faceImagePath!).readAsBytes())
          : null;
      final idBase64 = session.idImagePath != null
          ? base64Encode(await File(session.idImagePath!).readAsBytes())
          : null;

      final payload = {
        'deviceId': deviceId,
        'timestamp': DateTime.now().toIso8601String(),
        'sessionId': session.sessionId,
        'language': session.language.label,
        'faceImageBase64': faceBase64,
        'idImageBase64': idBase64,
        'ocrData': session.ocrData?.toJson(),
        'licenseType': session.licenseType?.label,
        'mobileNumber': session.mobileNumber,
        'emergencyContact': session.emergencyContact,
        'declarations': {
          'accurate': session.declarationAccurate,
          'biometric': session.declarationBiometric,
          'medical': session.declarationMedical,
        },
      };

      final response = await _dio.post('/license-application', data: payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final refId = response.data['referenceId'] as String?;
        return SubmissionResult.success(refId ?? _generateLocalRef());
      }

      return SubmissionResult.failure('Server returned ${response.statusCode}');
    } on DioException catch (e) {
      _log.e('API submission failed: ${e.message}');
      return SubmissionResult.failure(e.message ?? 'Network error');
    } catch (e) {
      _log.e('Unexpected submission error: $e');
      return SubmissionResult.failure('Unexpected error occurred');
    }
  }

  String _generateLocalRef() {
    final now = DateTime.now();
    return 'DRV-${now.year}-${now.millisecondsSinceEpoch.toString().substring(8)}';
  }
}
