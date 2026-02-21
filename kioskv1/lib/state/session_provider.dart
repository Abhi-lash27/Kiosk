import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drivepass_kiosk/models/session_model.dart';

/// Global session state provider
final sessionProvider = StateNotifierProvider<SessionNotifier, SessionModel>((ref) {
  return SessionNotifier();
});

class SessionNotifier extends StateNotifier<SessionModel> {
  SessionNotifier() : super(_newSession());

  static SessionModel _newSession() => SessionModel(
    sessionId: const Uuid().v4(),
    startTime: DateTime.now(),
  );

  // ── Language ──────────────────────────────────────────────────
  void setLanguage(AppLanguage lang) {
    state = state.copyWith(language: lang);
  }

  // ── Face ─────────────────────────────────────────────────────
  void setFaceImagePath(String path) {
    state = state.copyWith(faceImagePath: path);
  }

  // ── ID / OCR ─────────────────────────────────────────────────
  void setIdImagePath(String path) {
    state = state.copyWith(idImagePath: path);
  }

  void setOcrData(OcrData data) {
    state = state.copyWith(ocrData: data);
  }

  void updateOcrField({
    String? fullName,
    String? dateOfBirth,
    String? idNumber,
    String? address,
    String? nationality,
  }) {
    if (state.ocrData == null) return;
    state = state.copyWith(
      ocrData: state.ocrData!.copyWith(
        fullName: fullName,
        dateOfBirth: dateOfBirth,
        idNumber: idNumber,
        address: address,
        nationality: nationality,
      ),
    );
  }

  // ── Form fields ───────────────────────────────────────────────
  void setLicenseType(LicenseType type) {
    state = state.copyWith(licenseType: type);
  }

  void setMobileNumber(String number) {
    state = state.copyWith(mobileNumber: number);
  }

  void setEmergencyContact(String contact) {
    state = state.copyWith(emergencyContact: contact);
  }

  void setDeclarations({
    bool? accurate,
    bool? biometric,
    bool? medical,
  }) {
    state = state.copyWith(
      declarationAccurate: accurate,
      declarationBiometric: biometric,
      declarationMedical: medical,
    );
  }

  // ── Reference ID (post-submit) ────────────────────────────────
  void setApplicationReferenceId(String id) {
    state = state.copyWith(applicationReferenceId: id);
  }

  // ── Reset entire session ──────────────────────────────────────
  void reset() {
    state = _newSession();
  }
}
