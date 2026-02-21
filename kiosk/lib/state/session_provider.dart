import 'package:flutter_riverpod/legacy.dart';

class KioskSession {
  String? language;
  String? faceImagePath;
}

final sessionProvider =
    StateProvider<KioskSession>((ref) => KioskSession());