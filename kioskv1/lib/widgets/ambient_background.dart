import 'package:flutter/material.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';

class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Grid overlay
        CustomPaint(
          painter: _GridPainter(),
          size: Size.infinite,
        ),
        // Top-left orb
        Positioned(
          top: -150, left: -100,
          child: _Orb(
            size: 500,
            color: AppTheme.accentGlow.withOpacity(0.18),
          ),
        ),
        // Bottom-right orb
        Positioned(
          bottom: -100, right: -100,
          child: _Orb(
            size: 400,
            color: AppTheme.accentPrime.withOpacity(0.12),
          ),
        ),
        // Center-bottom gold orb
        Positioned(
          bottom: 80, left: 380,
          child: _Orb(
            size: 280,
            color: AppTheme.accentGold.withOpacity(0.07),
          ),
        ),
      ],
    );
  }
}

class _Orb extends StatefulWidget {
  final double size;
  final Color color;
  const _Orb({required this.size, required this.color});

  @override
  State<_Orb> createState() => _OrbState();
}

class _OrbState extends State<_Orb> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(
        opacity: _anim.value,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [widget.color, Colors.transparent],
            ),
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.accentPrime.withOpacity(0.025)
      ..strokeWidth = 1;
    const step = 60.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
