import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/models/session_model.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/buttons.dart';
import 'package:drivepass_kiosk/widgets/kiosk_scaffold.dart';

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  AppLanguage _selected = AppLanguage.english;

  @override
  Widget build(BuildContext context) {
    return KioskScaffold(
      currentStep: 0,
      stepLabel: 'Language',
      footer: KioskFooter(
        leading: SecondaryButton(
          label: '← Back',
          onPressed: () => context.go(AppRoutes.welcome),
        ),
        trailing: PrimaryButton(
          label: 'Continue →',
          onPressed: () {
            ref.read(sessionProvider.notifier).setLanguage(_selected);
            context.go(AppRoutes.faceCapture);
          },
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'SELECT LANGUAGE',
              style: TextStyle(
                fontFamily: 'Rajdhani',
                fontSize: 36, fontWeight: FontWeight.w600,
                letterSpacing: 4, color: AppTheme.textBright,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose your preferred language to continue',
              style: TextStyle(fontSize: 14, color: AppTheme.textMid),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 720,
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 2.0,
                children: AppLanguage.values.map((lang) =>
                  _LanguageCard(
                    language: lang,
                    isSelected: _selected == lang,
                    onTap: () => setState(() => _selected = lang),
                  ),
                ).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final AppLanguage language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accentPrime.withOpacity(0.08)
              : AppTheme.bgCard,
          border: Border.all(
            color: isSelected ? AppTheme.accentPrime : AppTheme.borderSubtle,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [BoxShadow(
                  color: AppTheme.accentPrime.withOpacity(0.2), blurRadius: 20)]
              : null,
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(language.flag, style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 8),
                  Text(
                    language.label,
                    style: const TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 18, fontWeight: FontWeight.w600,
                      letterSpacing: 1, color: AppTheme.textBright,
                    ),
                  ),
                  Text(
                    language.nativeLabel,
                    style: const TextStyle(
                      fontSize: 13, color: AppTheme.textMid,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Positioned(
                top: 8, right: 10,
                child: Container(
                  width: 18, height: 18,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.accentPrime,
                  ),
                  child: const Icon(Icons.check, size: 12, color: Colors.black),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
