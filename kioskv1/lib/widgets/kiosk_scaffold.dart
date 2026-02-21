import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/state/inactivity_provider.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/top_bar.dart';
import 'package:drivepass_kiosk/widgets/step_progress_bar.dart';
import 'package:drivepass_kiosk/widgets/chatbot_widget.dart';
import 'package:drivepass_kiosk/widgets/ambient_background.dart';

class KioskScaffold extends ConsumerWidget {
  final int? currentStep;          // 0-based; null = hide steps (welcome/success)
  final String stepLabel;
  final Widget body;
  final Widget? footer;
  final bool showChatbot;
  final VoidCallback? onTap;       // for registering activity anywhere

  const KioskScaffold({
    super.key,
    this.currentStep,
    this.stepLabel = '',
    required this.body,
    this.footer,
    this.showChatbot = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen for inactivity timeout
    final remaining = ref.watch(inactivityProvider);
    if (remaining == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(sessionProvider.notifier).reset();
        context.go(AppRoutes.welcome);
      });
    }

    return GestureDetector(
      onTap: () {
        ref.read(inactivityProvider.notifier)
            .registerActivity(GoRouter.of(context));
        onTap?.call();
      },
      onPanDown: (_) {
        ref.read(inactivityProvider.notifier)
            .registerActivity(GoRouter.of(context));
      },
      child: Scaffold(
        backgroundColor: AppTheme.bgVoid,
        body: Stack(
          children: [
            // ── Ambient background grid + orbs ──
            const AmbientBackground(),

            // ── Main layout ──
            Column(
              children: [
                if (currentStep != null) ...[
                  const TopBar(),
                  StepProgressBar(currentStep: currentStep!),
                ],
                Expanded(child: body),
                if (footer != null) footer!,
              ],
            ),

            // ── Inactivity strip at bottom ──
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: _InactivityStrip(
                fraction: ref.watch(inactivityProvider.notifier).progressFraction,
              ),
            ),

            // ── Chatbot FAB ──
            if (showChatbot) const ChatbotWidget(),
          ],
        ),
      ),
    );
  }
}

class _InactivityStrip extends StatelessWidget {
  final double fraction;
  const _InactivityStrip({required this.fraction});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      child: LayoutBuilder(builder: (ctx, constraints) {
        return Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(seconds: 1),
            width: constraints.maxWidth * fraction,
            height: 2,
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
            ),
          ),
        );
      }),
    );
  }
}
