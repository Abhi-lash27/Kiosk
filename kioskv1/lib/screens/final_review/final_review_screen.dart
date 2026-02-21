import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/services/api_service.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/buttons.dart';
import 'package:drivepass_kiosk/widgets/kiosk_scaffold.dart';

class FinalReviewScreen extends ConsumerStatefulWidget {
  const FinalReviewScreen({super.key});

  @override
  ConsumerState<FinalReviewScreen> createState() => _FinalReviewScreenState();
}

class _FinalReviewScreenState extends ConsumerState<FinalReviewScreen> {
  bool _isSubmitting = false;

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);

    final apiService = ref.read(apiServiceProvider);
    final session = ref.read(sessionProvider);

    final result = await apiService.submitApplication(
      session: session,
      deviceId: 'KIOSK-TERMINAL-01',
    );

    if (!mounted) return;

    if (result.success) {
      ref.read(sessionProvider.notifier)
          .setApplicationReferenceId(result.referenceId ?? '');
      context.go(AppRoutes.success);
    } else {
      setState(() => _isSubmitting = false);
      _showError(result.errorMessage ?? 'Submission failed. Please try again.');
    }
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('Submission Failed',
            style: TextStyle(color: AppTheme.accentDanger)),
        content: Text(msg, style: const TextStyle(color: AppTheme.textMid)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Retry', style: TextStyle(color: AppTheme.accentPrime)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final ocr = session.ocrData;

    return KioskScaffold(
      currentStep: 4,
      footer: KioskFooter(
        leading: SecondaryButton(
          label: '← Edit',
          onPressed: _isSubmitting ? null : () => context.go(AppRoutes.applicationForm),
        ),
        trailing: SuccessButton(
          label: 'Submit Application ✓',
          onPressed: _isSubmitting ? null : _submit,
          isLoading: _isSubmitting,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        child: Row(
          children: [
            // ── Left: biometric images ──
            SizedBox(
              width: 220,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'BIOMETRICS',
                    style: TextStyle(
                      fontSize: 10, letterSpacing: 2, color: AppTheme.textDim,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _imagePreview(
                    session.faceImagePath,
                    size: const Size(160, 180),
                    borderColor: AppTheme.accentPrime,
                    icon: Icons.person,
                    label: '✓ FACE VERIFIED',
                    labelColor: AppTheme.accentSuccess,
                  ),
                  const SizedBox(height: 16),
                  _imagePreview(
                    session.idImagePath,
                    size: const Size(160, 100),
                    borderColor: AppTheme.accentGold,
                    icon: Icons.credit_card,
                    label: '✓ ID SCANNED',
                    labelColor: AppTheme.accentGold,
                  ),
                ],
              ),
            ),
            // ── Divider ──
            Container(
              width: 1, height: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 28),
              color: AppTheme.borderSubtle,
            ),
            // ── Right: data ──
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section('PERSONAL INFORMATION', [
                      _ReviewRow('Full Name', ocr?.fullName ?? '—'),
                      _ReviewRow('Date of Birth', ocr?.dateOfBirth ?? '—'),
                      _ReviewRow('ID Number', ocr?.idNumber ?? '—', mono: true),
                      _ReviewRow('Address', ocr?.address ?? '—'),
                      _ReviewRow('Nationality', ocr?.nationality ?? '—'),
                    ]),
                    const SizedBox(height: 20),
                    _section('APPLICATION DETAILS', [
                      _ReviewRow(
                        'License Type',
                        session.licenseType != null
                            ? '${session.licenseType!.emoji} ${session.licenseType!.label}'
                            : '—',
                        accent: true,
                      ),
                      _ReviewRow('Mobile Number', session.mobileNumber ?? '—'),
                      _ReviewRow('Emergency Contact', session.emergencyContact ?? '—'),
                      _ReviewRow('Language', session.language.label),
                    ]),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.accentSuccess.withOpacity(0.05),
                        border: Border.all(
                            color: AppTheme.accentSuccess.withOpacity(0.2)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Wrap(
                        spacing: 16, runSpacing: 6,
                        children: [
                          if (session.declarationAccurate)
                            _Badge('✅ Accuracy Declaration'),
                          if (session.declarationBiometric)
                            _Badge('✅ Biometric Consent'),
                          if (session.declarationMedical)
                            _Badge('✅ Medical Declaration'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 10, letterSpacing: 3,
            color: AppTheme.accentPrime, fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        const Divider(color: AppTheme.borderSubtle, height: 1),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          childAspectRatio: 4,
          mainAxisSpacing: 6,
          crossAxisSpacing: 12,
          physics: const NeverScrollableScrollPhysics(),
          children: rows,
        ),
      ],
    );
  }

  Widget _imagePreview(
    String? path, {
    required Size size,
    required Color borderColor,
    required IconData icon,
    required String label,
    required Color labelColor,
  }) {
    return Column(
      children: [
        Container(
          width: size.width, height: size.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 2),
            boxShadow: [BoxShadow(color: borderColor.withOpacity(0.2), blurRadius: 20)],
            color: AppTheme.bgCard,
          ),
          child: path != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Image.file(File(path), fit: BoxFit.cover),
                )
              : Icon(icon, size: 40, color: AppTheme.textDim),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: labelColor.withOpacity(0.1),
            border: Border.all(color: labelColor.withOpacity(0.4)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10, letterSpacing: 1.5, color: labelColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label, value;
  final bool accent, mono;
  const _ReviewRow(this.label, this.value,
      {this.accent = false, this.mono = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
              fontSize: 9, letterSpacing: 2, color: AppTheme.textDim),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontFamily: mono ? 'SpaceMono' : null,
            fontSize: 14,
            color: accent ? AppTheme.accentPrime : AppTheme.textBright,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  const _Badge(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(fontSize: 12, color: AppTheme.textMid),
    );
  }
}
