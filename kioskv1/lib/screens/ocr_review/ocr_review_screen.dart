import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/models/session_model.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/buttons.dart';
import 'package:drivepass_kiosk/widgets/kiosk_scaffold.dart';

class OcrReviewScreen extends ConsumerStatefulWidget {
  const OcrReviewScreen({super.key});

  @override
  ConsumerState<OcrReviewScreen> createState() => _OcrReviewScreenState();
}

class _OcrReviewScreenState extends ConsumerState<OcrReviewScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _dobCtrl;
  late TextEditingController _idCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _natCtrl;

  @override
  void initState() {
    super.initState();
    final ocr = ref.read(sessionProvider).ocrData;
    _nameCtrl = TextEditingController(text: ocr?.fullName ?? '');
    _dobCtrl  = TextEditingController(text: ocr?.dateOfBirth ?? '');
    _idCtrl   = TextEditingController(text: ocr?.idNumber ?? '');
    _addrCtrl = TextEditingController(text: ocr?.address ?? '');
    _natCtrl  = TextEditingController(text: ocr?.nationality ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _idCtrl.dispose();
    _addrCtrl.dispose();
    _natCtrl.dispose();
    super.dispose();
  }

  void _save() {
    ref.read(sessionProvider.notifier).setOcrData(OcrData(
      fullName: _nameCtrl.text,
      dateOfBirth: _dobCtrl.text,
      idNumber: _idCtrl.text,
      address: _addrCtrl.text,
      nationality: _natCtrl.text,
    ));
    context.go(AppRoutes.applicationForm);
  }

  @override
  Widget build(BuildContext context) {
    return KioskScaffold(
      currentStep: 2,
      footer: KioskFooter(
        leading: SecondaryButton(
          label: '← Rescan',
          onPressed: () => context.go(AppRoutes.idCapture),
        ),
        trailing: PrimaryButton(label: 'Confirm →', onPressed: _save),
      ),
      body: Center(
        child: SizedBox(
          width: 780,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'REVIEW EXTRACTED DATA',
                style: TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 28, letterSpacing: 4, color: AppTheme.textBright,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Review the auto-extracted details. Tap any field to edit.',
                style: TextStyle(fontSize: 14, color: AppTheme.textMid),
              ),
              const SizedBox(height: 32),
              // Notice banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withOpacity(0.08),
                  border: Border.all(
                      color: AppTheme.accentGold.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Text('⚠️  ', style: TextStyle(fontSize: 16)),
                    Expanded(
                      child: Text(
                        'Data was automatically extracted via OCR. Please verify accuracy before continuing.',
                        style: TextStyle(
                          fontSize: 13, color: AppTheme.accentGold, height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(child: _OcrField(label: 'Full Name', ctrl: _nameCtrl)),
                  const SizedBox(width: 20),
                  Expanded(child: _OcrField(label: 'Date of Birth', ctrl: _dobCtrl)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _OcrField(label: 'ID Number', ctrl: _idCtrl, mono: true)),
                  const SizedBox(width: 20),
                  Expanded(child: _OcrField(label: 'Nationality', ctrl: _natCtrl)),
                ],
              ),
              const SizedBox(height: 16),
              _OcrField(label: 'Address', ctrl: _addrCtrl, maxLines: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _OcrField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final bool mono;
  final int maxLines;

  const _OcrField({
    required this.label,
    required this.ctrl,
    this.mono = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 10, letterSpacing: 2, color: AppTheme.textDim,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: TextStyle(
            fontFamily: mono ? 'SpaceMono' : null,
            fontSize: 15, color: AppTheme.textBright,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.bgCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppTheme.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppTheme.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppTheme.accentPrime, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
