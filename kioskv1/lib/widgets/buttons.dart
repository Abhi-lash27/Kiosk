import 'package:flutter/material.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';

// ── Primary (Cyan gradient) ───────────────────────────────────────────────────

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed != null ? AppTheme.primaryGradient : null,
          color: onPressed == null ? AppTheme.bgElevated : null,
          borderRadius: BorderRadius.circular(8),
          boxShadow: onPressed != null
              ? [BoxShadow(color: AppTheme.accentGlow.withOpacity(0.4), blurRadius: 20)]
              : null,
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: onPressed != null ? Colors.black : AppTheme.textDim,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.black,
                  ),
                )
              : Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 2,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Secondary (outlined) ──────────────────────────────────────────────────────

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double? width;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.accentPrime,
          side: const BorderSide(color: AppTheme.borderMid),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

// ── Success button ────────────────────────────────────────────────────────────

class SuccessButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const SuccessButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppTheme.successGradient,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentSuccess.withOpacity(0.3), blurRadius: 20),
          ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.black,
                  ),
                )
              : Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 2,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Kiosk footer bar ──────────────────────────────────────────────────────────

class KioskFooter extends StatelessWidget {
  final Widget? leading;
  final Widget? trailing;

  const KioskFooter({super.key, this.leading, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: Color(0xCC050810),
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          leading ?? const SizedBox.shrink(),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}
