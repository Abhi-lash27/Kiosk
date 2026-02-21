import 'package:flutter/foundation.dart';

/// Supported license types
enum LicenseType {
  lightVehicle('Light Vehicle', '🚗'),
  motorcycle('Motorcycle', '🏍'),
  heavyVehicle('Heavy Vehicle', '🚛'),
  bus('Bus', '🚌'),
  sportsCar('Sports Car', '🏎'),
  electricOnly('Electric Only', '⚡');

  const LicenseType(this.label, this.emoji);
  final String label;
  final String emoji;
}

/// Supported application languages
enum AppLanguage {
  english('English', 'English', '🇬🇧'),
  arabic('Arabic', 'العربية', '🇦🇪'),
  hindi('Hindi', 'हिंदी', '🇮🇳'),
  tamil('Tamil', 'தமிழ்', '🇮🇳'),
  french('French', 'Français', '🇫🇷'),
  spanish('Spanish', 'Español', '🇪🇸');

  const AppLanguage(this.label, this.nativeLabel, this.flag);
  final String label;
  final String nativeLabel;
  final String flag;
}

/// OCR-extracted data from the scanned ID document
@immutable
class OcrData {
  final String fullName;
  final String dateOfBirth;
  final String idNumber;
  final String address;
  final String nationality;

  const OcrData({
    required this.fullName,
    required this.dateOfBirth,
    required this.idNumber,
    required this.address,
    required this.nationality,
  });

  OcrData copyWith({
    String? fullName,
    String? dateOfBirth,
    String? idNumber,
    String? address,
    String? nationality,
  }) => OcrData(
    fullName: fullName ?? this.fullName,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    idNumber: idNumber ?? this.idNumber,
    address: address ?? this.address,
    nationality: nationality ?? this.nationality,
  );

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'dateOfBirth': dateOfBirth,
    'idNumber': idNumber,
    'address': address,
    'nationality': nationality,
  };
}

/// Full session state for one kiosk user interaction
@immutable
class SessionModel {
  final String sessionId;
  final DateTime startTime;
  final AppLanguage language;
  final String? faceImagePath;
  final String? idImagePath;
  final OcrData? ocrData;
  final LicenseType? licenseType;
  final String? mobileNumber;
  final String? emergencyContact;
  final bool declarationAccurate;
  final bool declarationBiometric;
  final bool declarationMedical;
  final String? applicationReferenceId;

  const SessionModel({
    required this.sessionId,
    required this.startTime,
    this.language = AppLanguage.english,
    this.faceImagePath,
    this.idImagePath,
    this.ocrData,
    this.licenseType,
    this.mobileNumber,
    this.emergencyContact,
    this.declarationAccurate = false,
    this.declarationBiometric = false,
    this.declarationMedical = false,
    this.applicationReferenceId,
  });

  SessionModel copyWith({
    AppLanguage? language,
    String? faceImagePath,
    String? idImagePath,
    OcrData? ocrData,
    LicenseType? licenseType,
    String? mobileNumber,
    String? emergencyContact,
    bool? declarationAccurate,
    bool? declarationBiometric,
    bool? declarationMedical,
    String? applicationReferenceId,
  }) => SessionModel(
    sessionId: sessionId,
    startTime: startTime,
    language: language ?? this.language,
    faceImagePath: faceImagePath ?? this.faceImagePath,
    idImagePath: idImagePath ?? this.idImagePath,
    ocrData: ocrData ?? this.ocrData,
    licenseType: licenseType ?? this.licenseType,
    mobileNumber: mobileNumber ?? this.mobileNumber,
    emergencyContact: emergencyContact ?? this.emergencyContact,
    declarationAccurate: declarationAccurate ?? this.declarationAccurate,
    declarationBiometric: declarationBiometric ?? this.declarationBiometric,
    declarationMedical: declarationMedical ?? this.declarationMedical,
    applicationReferenceId: applicationReferenceId ?? this.applicationReferenceId,
  );

  Map<String, dynamic> toJson() => {
    'sessionId': sessionId,
    'startTime': startTime.toIso8601String(),
    'language': language.label,
    'licenseType': licenseType?.label,
    'mobileNumber': mobileNumber,
    'emergencyContact': emergencyContact,
    'ocrData': ocrData?.toJson(),
    'declarations': {
      'accurate': declarationAccurate,
      'biometric': declarationBiometric,
      'medical': declarationMedical,
    },
  };
}
