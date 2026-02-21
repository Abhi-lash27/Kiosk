import 'package:go_router/go_router.dart';
import '../features/welcome/welcome_screen.dart';
import '../features/language/language_screen.dart';
import '../features/face_capture/face_capture_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/language',
      builder: (context, state) => const LanguageScreen(),
    ),
    GoRoute(
      path: '/face',
      builder: (context, state) => const FaceCaptureScreen(),
    ),
  ],
);