import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/screens/welcome/welcome_screen.dart';
import 'package:drivepass_kiosk/screens/language/language_screen.dart';
import 'package:drivepass_kiosk/screens/face_capture/face_capture_screen.dart';
import 'package:drivepass_kiosk/screens/face_review/face_review_screen.dart';
import 'package:drivepass_kiosk/screens/id_capture/id_capture_screen.dart';
import 'package:drivepass_kiosk/screens/ocr_review/ocr_review_screen.dart';
import 'package:drivepass_kiosk/screens/application_form/application_form_screen.dart';
import 'package:drivepass_kiosk/screens/final_review/final_review_screen.dart';
import 'package:drivepass_kiosk/screens/success/success_screen.dart';

/// Route name constants
abstract class AppRoutes {
  static const welcome         = '/';
  static const language        = '/language';
  static const faceCapture     = '/face-capture';
  static const faceReview      = '/face-review';
  static const idCapture       = '/id-capture';
  static const ocrReview       = '/ocr-review';
  static const applicationForm = '/application-form';
  static const finalReview     = '/final-review';
  static const success         = '/success';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.welcome,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        pageBuilder: (ctx, state) => _fadeTransition(ctx, state, const WelcomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.language,
        name: 'language',
        pageBuilder: (ctx, state) => _slideTransition(ctx, state, const LanguageScreen()),
      ),
      GoRoute(
        path: AppRoutes.faceCapture,
        name: 'faceCapture',
        pageBuilder: (ctx, state) => _slideTransition(ctx, state, const FaceCaptureScreen()),
      ),
      GoRoute(
        path: AppRoutes.faceReview,
        name: 'faceReview',
        pageBuilder: (ctx, state) => _slideTransition(ctx, state, const FaceReviewScreen()),
      ),
      GoRoute(
        path: AppRoutes.idCapture,
        name: 'idCapture',
        pageBuilder: (ctx, state) => _slideTransition(ctx, state, const IdCaptureScreen()),
      ),
      GoRoute(
        path: AppRoutes.ocrReview,
        name: 'ocrReview',
        pageBuilder: (ctx, state) => _slideTransition(ctx, state, const OcrReviewScreen()),
      ),
      GoRoute(
        path: AppRoutes.applicationForm,
        name: 'applicationForm',
        pageBuilder: (ctx, state) => _slideTransition(ctx, state, const ApplicationFormScreen()),
      ),
      GoRoute(
        path: AppRoutes.finalReview,
        name: 'finalReview',
        pageBuilder: (ctx, state) => _slideTransition(ctx, state, const FinalReviewScreen()),
      ),
      GoRoute(
        path: AppRoutes.success,
        name: 'success',
        pageBuilder: (ctx, state) => _fadeTransition(ctx, state, const SuccessScreen()),
      ),
    ],
  );
});

CustomTransitionPage _fadeTransition(
  BuildContext ctx, GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 600),
    transitionsBuilder: (ctx, anim, secondaryAnim, child) {
      return FadeTransition(opacity: anim, child: child);
    },
  );
}

CustomTransitionPage _slideTransition(
  BuildContext ctx, GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 450),
    transitionsBuilder: (ctx, anim, secondaryAnim, child) {
      final tween = Tween(begin: const Offset(0.04, 0), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOutCubic));
      return SlideTransition(
        position: anim.drive(tween),
        child: FadeTransition(opacity: anim, child: child),
      );
    },
  );
}
