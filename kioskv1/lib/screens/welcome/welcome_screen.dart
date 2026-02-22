import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/ambient_background.dart';
import 'package:drivepass_kiosk/widgets/chatbot_widget.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotateCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _floatAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
    _floatAnim = Tween(begin: -8.0, end: 8.0)
        .animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _rotateCtrl.dispose();
    _floatCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgVoid,
      body: Stack(
        children: [
          const AmbientBackground(),
          FadeTransition(
            opacity: _fadeAnim,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Animated emblem ──
                  _buildEmblem(),
                  const SizedBox(height: 32),
                  // ── Title ──
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Colors.white, AppTheme.accentPrime, AppTheme.accentGlow],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: const Text(
                      'APP TITLE',
                      style: TextStyle(
                        fontFamily: 'Rajdhani',
                        fontSize: 72, fontWeight: FontWeight.w700,
                        letterSpacing: 10, color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'DRIVING LICENSE APPLICATION SYSTEM',
                    style: TextStyle(
                      fontSize: 12, letterSpacing: 5,
                      color: AppTheme.textMid,
                    ),
                  ),
                  const SizedBox(height: 60),
                  // ── Touch button ──
                  _buildTouchButton(context),
                ],
              ),
            ),
          ),
          // ── Language hints at bottom ──
          Positioned(
            bottom: 28,
            left: 0, right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ['English', 'العربية', 'हिंदी', 'தமிழ்'].map((lang) =>
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    lang,
                    style: const TextStyle(
                      fontSize: 12, color: AppTheme.textDim, letterSpacing: 1,
                    ),
                  ),
                ),
              ).toList(),
            ),
          ),
          const ChatbotWidget(),
        ],
      ),
    );
  }

  Widget _buildEmblem() {
    return AnimatedBuilder(
      animation: _rotateCtrl,
      builder: (_, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer dashed ring
            Transform.rotate(
              angle: _rotateCtrl.value * 2 * math.pi,
              child: Container(
                width: 130, height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.accentPrime.withOpacity(0.15),
                    width: 1,
                  ),
                ),
              ),
            ),
            // Middle ring
            Transform.rotate(
              angle: -_rotateCtrl.value * 2 * math.pi * 0.6,
              child: Container(
                width: 110, height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.accentPrime.withOpacity(0.3),
                    width: 1,
                    // TODO: dashed border requires custom painter
                  ),
                ),
              ),
            ),
            // Inner glowing ring
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.accentPrime, width: 2),
                boxShadow: AppTheme.glowPrime,
              ),
            ),
            // Icon
            const Text('🚗', style: TextStyle(fontSize: 36)),
          ],
        );
      },
    );
  }

  Widget _buildTouchButton(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatAnim,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _floatAnim.value),
        child: child,
      ),
      child: GestureDetector(
        onTap: () => context.go(AppRoutes.language),
        child: Column(
          children: [
            Container(
              width: 144, height: 144,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.accentPrime.withOpacity(0.35),
                  width: 2,
                ),
              ),
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentGlow.withOpacity(0.25),
                      AppTheme.accentPrime.withOpacity(0.1),
                    ],
                  ),
                  border: Border.all(
                    color: AppTheme.accentPrime.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: const Center(
                  child: Text('👆', style: TextStyle(fontSize: 40)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'TOUCH TO BEGIN',
              style: TextStyle(
                fontFamily: 'Rajdhani',
                fontSize: 13, letterSpacing: 4,
                color: AppTheme.textMid, fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
