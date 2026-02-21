import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/buttons.dart';
import 'package:drivepass_kiosk/widgets/kiosk_scaffold.dart';

class FaceReviewScreen extends ConsumerWidget {
  const FaceReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final imagePath = session.faceImagePath;

    return KioskScaffold(
      currentStep: 1,
      footer: KioskFooter(
        leading: SecondaryButton(
          label: '↺ Retake',
          onPressed: () => context.go(AppRoutes.faceCapture),
        ),
        trailing: PrimaryButton(
          label: 'Confirm →',
          onPressed: () => context.go(AppRoutes.idCapture),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'REVIEW YOUR PHOTO',
              style: TextStyle(
                fontFamily: 'Rajdhani',
                fontSize: 28, letterSpacing: 4, color: AppTheme.textBright,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Make sure your face is clearly visible',
              style: TextStyle(fontSize: 14, color: AppTheme.textMid),
            ),
            const SizedBox(height: 40),
            // Image preview
            Container(
              width: 280, height: 340,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.accentPrime, width: 2),
                boxShadow: AppTheme.glowPrime,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: imagePath != null
                    ? Image.file(File(imagePath), fit: BoxFit.cover)
                    : const Center(
                        child: Icon(
                          Icons.person,
                          size: 100, color: AppTheme.textDim,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.accentSuccess.withOpacity(0.1),
                border: Border.all(
                  color: AppTheme.accentSuccess.withOpacity(0.4),
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 16, color: AppTheme.accentSuccess),
                  SizedBox(width: 8),
                  Text(
                    'FACE VERIFIED',
                    style: TextStyle(
                      fontSize: 11, letterSpacing: 2,
                      color: AppTheme.accentSuccess, fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
