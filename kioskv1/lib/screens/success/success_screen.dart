import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/ambient_background.dart';
import 'package:drivepass_kiosk/widgets/chatbot_widget.dart';

class SuccessScreen extends ConsumerStatefulWidget {
  const SuccessScreen({super.key});

  @override
  ConsumerState<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends ConsumerState<SuccessScreen>
    with SingleTickerProviderStateMixin {
  int _countdown = 30;
  Timer? _timer;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _countdown--);
      if (_countdown <= 0) {
        t.cancel();
        ref.read(sessionProvider.notifier).reset();
        context.go(AppRoutes.welcome);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final refId = ref.watch(sessionProvider).applicationReferenceId ?? 'DRV-PENDING';

    return Scaffold(
      backgroundColor: AppTheme.bgVoid,
      body: Stack(
        children: [
          const AmbientBackground(),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Success icon ──
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (_, child) => Container(
                    width: 130, height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [Color(0x3300FFA3), Color(0x0000FFA3)],
                      ),
                      border: Border.all(color: AppTheme.accentSuccess, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentSuccess.withOpacity(
                              0.3 + _pulseCtrl.value * 0.4),
                          blurRadius: 40 + _pulseCtrl.value * 30,
                        ),
                      ],
                    ),
                    child: child,
                  ),
                  child: const Center(
                    child: Text('✅', style: TextStyle(fontSize: 54)),
                  ),
                ),
                const SizedBox(height: 32),
                // ── Title ──
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.white, AppTheme.accentSuccess],
                  ).createShader(bounds),
                  child: const Text(
                    'APPLICATION SUBMITTED!',
                    style: TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 46, fontWeight: FontWeight.w700,
                      letterSpacing: 4, color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Your driving license application has been received and is being processed.',
                  style: TextStyle(fontSize: 15, color: AppTheme.textMid),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 36),
                // ── Reference card ──
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 52, vertical: 24),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    border: Border.all(
                        color: AppTheme.accentSuccess.withOpacity(0.35)),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: AppTheme.glowSuccess,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'APPLICATION REFERENCE ID',
                        style: TextStyle(
                          fontSize: 11, letterSpacing: 3,
                          color: AppTheme.textDim,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        refId,
                        style: const TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 28, color: AppTheme.accentSuccess,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'You will be notified via SMS when your application is processed.\nPlease retain your reference ID for tracking.',
                  style: TextStyle(
                      fontSize: 13, color: AppTheme.textDim, height: 1.8),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                // ── Countdown ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _CountdownRing(countdown: _countdown),
                    const SizedBox(width: 14),
                    const Text(
                      'Returning to home screen...',
                      style: TextStyle(fontSize: 13, color: AppTheme.textDim),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const ChatbotWidget(),
        ],
      ),
    );
  }
}

class _CountdownRing extends StatelessWidget {
  final int countdown;
  const _CountdownRing({required this.countdown});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68, height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.bgCard,
        border: Border.all(color: AppTheme.borderSubtle, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$countdown',
            style: const TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 22, color: AppTheme.accentPrime, height: 1,
            ),
          ),
          const Text(
            'sec',
            style: TextStyle(
                fontSize: 9, color: AppTheme.textDim, letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}
