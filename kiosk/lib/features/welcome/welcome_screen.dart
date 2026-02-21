import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  DESIGN TOKENS
// ─────────────────────────────────────────────────────────────────────────────
class _C {
  static const Color bg          = Color(0xFF060E1E);
  static const Color navy        = Color(0xFF0B1A30);
  static const Color navyMid     = Color(0xFF112444);
  static const Color navyLight   = Color(0xFF1A3560);
  static const Color gold        = Color(0xFFBF9532);
  static const Color goldLight   = Color(0xFFE2B84A);
  static const Color goldGlow    = Color(0xFFD4A93A);
  static const Color white       = Color(0xFFEDF1F7);
  static const Color whiteMuted  = Color(0xFF8FA3BF);
  static const Color accent      = Color(0xFF2F6FBE);
  static const Color accentLight = Color(0xFF4A8FDE);
}

// ─────────────────────────────────────────────────────────────────────────────
//  WELCOME SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {

  // ── Animation controllers ──────────────────────────────────────────────────
  late final AnimationController _enterCtrl;   // staggered entrance
  late final AnimationController _pulseCtrl;   // seal pulse
  late final AnimationController _scanCtrl;    // horizontal scan line
  late final AnimationController _shimCtrl;    // gold shimmer on button
  late final AnimationController _btnHoldCtrl; // press-and-hold ring

  // ── Entrance animations (staggered) ───────────────────────────────────────
  late final Animation<double>  _headerFade;
  late final Animation<Offset>  _headerSlide;
  late final Animation<double>  _sealFade;
  late final Animation<double>  _sealScale;
  late final Animation<double>  _divFade;
  late final Animation<double>  _divWidth;    // 0→1 width factor
  late final Animation<double>  _bodyFade;
  late final Animation<Offset>  _bodySlide;
  late final Animation<double>  _cardFade;
  late final Animation<Offset>  _cardSlide;
  late final Animation<double>  _footerFade;

  // ── Idle loop animations ───────────────────────────────────────────────────
  late final Animation<double> _pulse;
  late final Animation<double> _scan;
  late final Animation<double> _shim;

  // ── Button state ──────────────────────────────────────────────────────────
  bool _btnPressed = false;

  @override
  void initState() {
    super.initState();

    // — Entrance controller (3 s total) ——————————————————————————————————————
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward();

    A<double> ease(double s, double e, {Curve c = Curves.easeOut}) =>
        CurvedAnimation(
          parent: _enterCtrl,
          curve: Interval(s, e, curve: c),
        );

    A<Offset> slide(double s, double e, Offset from) =>
        Tween<Offset>(begin: from, end: Offset.zero).animate(
          CurvedAnimation(
            parent: _enterCtrl,
            curve: Interval(s, e, curve: Curves.easeOutCubic),
          ),
        );

    _headerFade  = ease(0.00, 0.25);
    _headerSlide = slide(0.00, 0.25, const Offset(0, -0.4));
    _sealFade    = ease(0.15, 0.40);
    _sealScale   = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(0.15, 0.45, curve: Curves.easeOutBack)));
    _divFade     = ease(0.35, 0.55);
    _divWidth    = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(0.35, 0.60, curve: Curves.easeInOut)));
    _bodyFade    = ease(0.45, 0.68);
    _bodySlide   = slide(0.45, 0.68, const Offset(0, 0.3));
    _cardFade    = ease(0.55, 0.80);
    _cardSlide   = slide(0.55, 0.80, const Offset(0.15, 0));
    _footerFade  = ease(0.72, 0.95);

    // — Pulse (seal) ——————————————————————————————————————————————————————————
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // — Scan line ————————————————————————————————————————————————————————————
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    )..repeat();
    _scan = _scanCtrl;

    // — Shimmer ——————————————————————————————————————————————————————————————
    _shimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _shim = _shimCtrl;

    // — Button hold ring ——————————————————————————————————————————————————————
    _btnHoldCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _btnHoldCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        context.go('/language');
      }
    });
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _pulseCtrl.dispose();
    _scanCtrl.dispose();
    _shimCtrl.dispose();
    _btnHoldCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  void _onBtnDown(_) {
    setState(() => _btnPressed = true);
    _btnHoldCtrl.forward();
  }

  void _onBtnUp(_) {
    setState(() => _btnPressed = false);
    _btnHoldCtrl.reset();
  }

  void _onBtnCancel(_) {
    setState(() => _btnPressed = false);
    _btnHoldCtrl.reset();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [

          // ── 1. Background grid ──────────────────────────────────────────
          CustomPaint(painter: _GridPainter(), size: size),

          // ── 2. Deep radial vignette glow ────────────────────────────────
          _radialGlow(size),

          // ── 3. Scan line ────────────────────────────────────────────────
          AnimatedBuilder(
            animation: _scan,
            builder: (_, __) => Positioned(
              top: _scan.value * size.height,
              left: 0, right: 0,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Colors.transparent,
                    _C.accentLight.withOpacity(0.12),
                    _C.accentLight.withOpacity(0.28),
                    _C.accentLight.withOpacity(0.12),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
          ),

          // ── 4. Corner brackets ──────────────────────────────────────────
          ..._corners(size),

          // ── 5. Top header bar ───────────────────────────────────────────
          SlideTransition(
            position: _headerSlide,
            child: FadeTransition(
              opacity: _headerFade,
              child: _TopBar(),
            ),
          ),

          // ── 6. Main layout ──────────────────────────────────────────────
          _mainContent(size),

          // ── 7. Bottom status bar ────────────────────────────────────────
          FadeTransition(
            opacity: _footerFade,
            child: _BottomBar(),
          ),
        ],
      ),
    );
  }

  // ── Main content (two-column) ──────────────────────────────────────────────
  Widget _mainContent(Size size) {
    return Center(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [

          // LEFT — text identity block
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.only(left: 80),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Seal
                  FadeTransition(
                    opacity: _sealFade,
                    child: ScaleTransition(
                      scale: _sealScale,
                      child: AnimatedBuilder(
                        animation: _pulse,
                        builder: (_, child) =>
                            Transform.scale(scale: _pulse.value, child: child),
                        child: _Seal(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Gold horizontal rule — animates width
                  FadeTransition(
                    opacity: _divFade,
                    child: AnimatedBuilder(
                      animation: _divWidth,
                      builder: (_, __) => Container(
                        width: 260 * _divWidth.value,
                        height: 1.5,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            _C.gold,
                            _C.goldLight,
                            _C.gold.withOpacity(0.2),
                          ]),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Main title
                  SlideTransition(
                    position: _bodySlide,
                    child: FadeTransition(
                      opacity: _bodyFade,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WELCOME',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 58,
                              fontWeight: FontWeight.w700,
                              color: _C.white,
                              letterSpacing: 12,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ShimmerLabel(
                            text: 'CITIZEN SERVICES PORTAL',
                            animation: _shim,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Thin accent rule
                  FadeTransition(
                    opacity: _divFade,
                    child: AnimatedBuilder(
                      animation: _divWidth,
                      builder: (_, __) => Container(
                        width: 100 * _divWidth.value,
                        height: 1,
                        color: _C.gold.withOpacity(0.45),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Sub-copy
                  SlideTransition(
                    position: _bodySlide,
                    child: FadeTransition(
                      opacity: _bodyFade,
                      child: Text(
                        'Begin your secure identity verification process.\nAll services are encrypted and confidential.',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 16,
                          height: 1.7,
                          color: _C.whiteMuted,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // RIGHT — glass action card
          Expanded(
            flex: 4,
            child: FadeTransition(
              opacity: _cardFade,
              child: SlideTransition(
                position: _cardSlide,
                child: Center(child: _ActionCard(
                  shimAnimation: _shim,
                  btnPressed: _btnPressed,
                  holdCtrl: _btnHoldCtrl,
                  onDown: _onBtnDown,
                  onUp: _onBtnUp,
                )),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _radialGlow(Size size) {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.1, 0.0),
            radius: 0.9,
            colors: [
              _C.navyLight.withOpacity(0.3),
              _C.bg.withOpacity(0.0),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _corners(Size size) {
    Widget corner(Alignment align, bool fx, bool fy) => Align(
      alignment: align,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(fx ? -1 : 1, fy ? -1 : 1, 1),
          child: CustomPaint(
            size: const Size(52, 52),
            painter: _CornerPainter(),
          ),
        ),
      ),
    );
    return [
      corner(Alignment.topLeft,     false, false),
      corner(Alignment.topRight,    true,  false),
      corner(Alignment.bottomLeft,  false, true),
      corner(Alignment.bottomRight, true,  true),
    ];
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TOP BAR
// ─────────────────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0, left: 0, right: 0,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 36),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: _C.gold.withOpacity(0.18), width: 1),
          ),
          gradient: LinearGradient(
            colors: [_C.navyMid.withOpacity(0.8), Colors.transparent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.shield_outlined, size: 14, color: _C.gold.withOpacity(0.7)),
            const SizedBox(width: 8),
            Text(
              'MINISTRY OF PUBLIC SERVICES  ·  OFFICIAL TERMINAL',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 10,
                letterSpacing: 2.5,
                color: _C.gold.withOpacity(0.6),
              ),
            ),
            const Spacer(),
            _BlinkDot(),
            const SizedBox(width: 6),
            Text(
              'SYSTEM ONLINE',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2,
                color: const Color(0xFF3BDA7A).withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BOTTOM BAR
// ─────────────────────────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 36),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: _C.gold.withOpacity(0.15), width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 10, color: _C.whiteMuted.withOpacity(0.4)),
            const SizedBox(width: 7),
            Text(
              'SECURE  ·  ENCRYPTED  ·  CONFIDENTIAL  ·  OFFICIAL USE ONLY',
              style: TextStyle(
                fontSize: 9.5,
                letterSpacing: 2.2,
                color: _C.whiteMuted.withOpacity(0.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  GOVERNMENT SEAL
// ─────────────────────────────────────────────────────────────────────────────
class _Seal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 108,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [_C.navyLight, _C.navyMid],
        ),
        border: Border.all(color: _C.gold, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: _C.gold.withOpacity(0.22),
            blurRadius: 28,
            spreadRadius: 4,
          ),
          BoxShadow(
            color: _C.accent.withOpacity(0.12),
            blurRadius: 48,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(108, 108),
            painter: _SealDotRingPainter(),
          ),
          const Icon(
            Icons.account_balance_rounded,
            size: 40,
            color: _C.gold,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ACTION CARD  (the glass card with the CTA button)
// ─────────────────────────────────────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  final Animation<double> shimAnimation;
  final bool btnPressed;
  final AnimationController holdCtrl;
  final PointerDownEventListener onDown;
  final PointerUpEventListener onUp;

  const _ActionCard({
    required this.shimAnimation,
    required this.btnPressed,
    required this.holdCtrl,
    required this.onDown,
    required this.onUp,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: 380,
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 52),
          decoration: BoxDecoration(
            color: _C.navyMid.withOpacity(0.55),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _C.gold.withOpacity(0.22),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.45),
                blurRadius: 60,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // Fingerprint icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.navyLight.withOpacity(0.5),
                  border: Border.all(color: _C.gold.withOpacity(0.3), width: 1),
                ),
                child: const Icon(
                  Icons.fingerprint_rounded,
                  size: 34,
                  color: _C.goldLight,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'TOUCH TO CONTINUE',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 4,
                  color: _C.white,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Tap the button below to begin\nyour verification journey.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: _C.whiteMuted,
                  letterSpacing: 0.3,
                ),
              ),

              const SizedBox(height: 36),

              // Thin gold rule
              Container(
                height: 1,
                color: _C.gold.withOpacity(0.15),
              ),

              const SizedBox(height: 36),

              // ── CTA Button ────────────────────────────────────────────
              Listener(
                onPointerDown: onDown,
                onPointerUp: onUp,
                onPointerCancel: (PointerCancelEvent event) => onUp(
                  PointerUpEvent(
                    position: event.position,
                    timeStamp: event.timeStamp,
                  ),
                ),
                child: _GoldButton(
                  shimAnimation: shimAnimation,
                  holdCtrl: holdCtrl,
                  pressed: btnPressed,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, size: 10,
                      color: _C.whiteMuted.withOpacity(0.4)),
                  const SizedBox(width: 5),
                  Text(
                    'Tap and hold to confirm',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: _C.whiteMuted.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  GOLD CTA BUTTON  (with tap-and-hold ring progress)
// ─────────────────────────────────────────────────────────────────────────────
class _GoldButton extends StatelessWidget {
  final Animation<double> shimAnimation;
  final AnimationController holdCtrl;
  final bool pressed;

  const _GoldButton({
    required this.shimAnimation,
    required this.holdCtrl,
    required this.pressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([shimAnimation, holdCtrl]),
      builder: (_, __) {
        final shimX = shimAnimation.value;
        final progress = holdCtrl.value;

        return Stack(
          alignment: Alignment.center,
          children: [

            // Progress ring
            SizedBox(
              width: 220,
              height: 64,
              child: CustomPaint(
                painter: _RingProgressPainter(progress),
              ),
            ),

            // Button body
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 200,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  colors: pressed
                      ? [_C.goldLight, _C.gold]
                      : [_C.gold, _C.goldGlow, _C.gold],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _C.gold.withOpacity(pressed ? 0.55 : 0.3),
                    blurRadius: pressed ? 30 : 16,
                    spreadRadius: pressed ? 3 : 0,
                  ),
                ],
              ),
              child: ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    colors: [
                      _C.navy,
                      _C.navyLight,
                      _C.navy,
                    ],
                    stops: [
                      (shimX - 0.3).clamp(0.0, 1.0),
                      shimX,
                      (shimX + 0.3).clamp(0.0, 1.0),
                    ],
                  ).createShader(bounds);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.arrow_forward_rounded,
                        size: 18, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      'CONTINUE',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SHIMMER LABEL
// ─────────────────────────────────────────────────────────────────────────────
class _ShimmerLabel extends StatelessWidget {
  final String text;
  final Animation<double> animation;

  const _ShimmerLabel({required this.text, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        return ShaderMask(
          shaderCallback: (bounds) {
            final offset = animation.value * (bounds.width + 140) - 70;
            return LinearGradient(
              colors: [_C.gold, _C.goldLight, _C.gold],
              stops: const [0.0, 0.5, 1.0],
              transform: _SlideTransform(offset),
            ).createShader(bounds);
          },
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 12,
              fontWeight: FontWeight.w400,
              letterSpacing: 5,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BLINKING ONLINE DOT
// ─────────────────────────────────────────────────────────────────────────────
class _BlinkDot extends StatefulWidget {
  @override
  State<_BlinkDot> createState() => _BlinkDotState();
}

class _BlinkDotState extends State<_BlinkDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(_ctrl),
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF3BDA7A),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  CUSTOM PAINTERS
// ─────────────────────────────────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF1A3560).withOpacity(0.22)
      ..strokeWidth = 0.6;
    const double s = 56;
    for (double x = 0; x <= size.width; x += s) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y <= size.height; y += s) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final dotPaint = Paint()
      ..color = _C.gold.withOpacity(0.055)
      ..style = PaintingStyle.fill;
    for (double x = 0; x <= size.width; x += s) {
      for (double y = 0; y <= size.height; y += s) {
        canvas.drawCircle(Offset(x, y), 1.4, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _C.gold
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    final a = size.width * 0.46;
    canvas.drawLine(Offset(0, a), Offset.zero, paint);
    canvas.drawLine(Offset.zero, Offset(a, 0), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

class _SealDotRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _C.gold.withOpacity(0.38)
      ..style = PaintingStyle.fill;
    const int n = 24;
    final r = size.width / 2 - 9;
    final c = Offset(size.width / 2, size.height / 2);
    for (int i = 0; i < n; i++) {
      final a = (i / n) * 2 * math.pi - math.pi / 2;
      canvas.drawCircle(Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a)), 1.4, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

class _RingProgressPainter extends CustomPainter {
  final double progress;
  _RingProgressPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width - 6,
      height: size.height - 6,
    );
    final paint = Paint()
      ..color = _C.goldLight.withOpacity(0.8)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingProgressPainter old) => old.progress != progress;
}

// ─────────────────────────────────────────────────────────────────────────────
//  GRADIENT TRANSFORM (shimmer slide)
// ─────────────────────────────────────────────────────────────────────────────
class _SlideTransform extends GradientTransform {
  final double tx;
  const _SlideTransform(this.tx);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(tx, 0, 0);
}

// ── Convenience typedef ───────────────────────────────────────────────────────
typedef A<T> = Animation<T>;