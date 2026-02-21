import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:logger/logger.dart';
import 'package:drivepass_kiosk/models/session_model.dart';

final _log = Logger();

final ocrServiceProvider = Provider<OcrService>((ref) => OcrService());

class OcrService {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Processes an image file path and returns extracted [OcrData].
  Future<OcrData?> extractFromImage(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final result = await _recognizer.processImage(inputImage);
      return _parseText(result.text);
    } catch (e) {
      _log.e('OCR error: $e');
      return null;
    }
  }

  /// Heuristic parser – adapt regex patterns to match your target ID format.
  OcrData _parseText(String rawText) {
    _log.d('OCR raw text:\n$rawText');

    final lines = rawText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    String fullName = '';
    String dob = '';
    String idNumber = '';
    String address = '';
    String nationality = '';

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      // Name – look for line after "Name:" label
      if (RegExp(r'^name[:\s]', caseSensitive: false).hasMatch(line)) {
        fullName = line.replaceAll(RegExp(r'^name[:\s]+', caseSensitive: false), '').trim();
        if (fullName.isEmpty && i + 1 < lines.length) fullName = lines[i + 1];
      }

      // Date of birth – common patterns: DD/MM/YYYY, DD-MM-YYYY, YYYY-MM-DD
      final dobMatch = RegExp(
        r'(\d{2}[\/\-]\d{2}[\/\-]\d{4}|\d{4}[\/\-]\d{2}[\/\-]\d{2})',
      ).firstMatch(line);
      if (dobMatch != null && dob.isEmpty) {
        dob = dobMatch.group(0) ?? '';
      }

      // ID Number – digits, possibly with dashes
      final idMatch = RegExp(r'\b(\d{3}-\d{4}-\d{7,}|\d{9,16})\b').firstMatch(line);
      if (idMatch != null && idNumber.isEmpty) {
        idNumber = idMatch.group(0) ?? '';
      }

      // Nationality
      if (RegExp(r'nationality|citizen', caseSensitive: false).hasMatch(line)) {
        nationality = line.replaceAll(RegExp(r'^nationality[:\s]+', caseSensitive: false), '').trim();
        if (nationality.isEmpty && i + 1 < lines.length) nationality = lines[i + 1];
      }

      // Address – look for flat/building/street keywords
      if (RegExp(r'flat|villa|building|street|road|ave|block', caseSensitive: false).hasMatch(line)) {
        address = line;
        if (i + 1 < lines.length) address += ', ${lines[i + 1]}';
      }
    }

    return OcrData(
      fullName: fullName.isNotEmpty ? fullName : 'Unable to extract',
      dateOfBirth: dob.isNotEmpty ? dob : 'Unable to extract',
      idNumber: idNumber.isNotEmpty ? idNumber : 'Unable to extract',
      address: address.isNotEmpty ? address : 'Unable to extract',
      nationality: nationality.isNotEmpty ? nationality : 'Unable to extract',
    );
  }

  Future<void> dispose() async {
    await _recognizer.close();
  }
}
