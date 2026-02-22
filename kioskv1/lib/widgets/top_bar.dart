import 'dart:async';
import 'package:flutter/material.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';

class TopBar extends StatefulWidget {
  const TopBar({super.key});

  @override
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> {
  late Timer _timer;
  String _time = '';

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _time =
          '${_pad(now.hour)}:${_pad(now.minute)}:${_pad(now.second)}';
    });
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: const BoxDecoration(
        color: Color(0xCC050810),
        border: Border(
          bottom: BorderSide(color: AppTheme.borderSubtle),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        children: [
          // Logo
          Row(
            children: [
              _BlinkDot(),
              const SizedBox(width: 10),
              const Text(
                'APP TITLE',
                style: TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 20, fontWeight: FontWeight.w700,
                  letterSpacing: 3, color: AppTheme.accentPrime,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Clock
          Text(
            _time,
            style: const TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 13, color: AppTheme.textMid, letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlinkDot extends StatefulWidget {
  @override
  State<_BlinkDot> createState() => _BlinkDotState();
}

class _BlinkDotState extends State<_BlinkDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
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
      opacity: Tween(begin: 0.3, end: 1.0).animate(_ctrl),
      child: Container(
        width: 8, height: 8,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.accentPrime,
          boxShadow: [
            BoxShadow(color: AppTheme.accentPrime, blurRadius: 6),
          ],
        ),
      ),
    );
  }
}
