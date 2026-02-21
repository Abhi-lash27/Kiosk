import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/models/session_model.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';
import 'package:drivepass_kiosk/widgets/buttons.dart';
import 'package:drivepass_kiosk/widgets/kiosk_scaffold.dart';

class ApplicationFormScreen extends ConsumerStatefulWidget {
  const ApplicationFormScreen({super.key});

  @override
  ConsumerState<ApplicationFormScreen> createState() =>
      _ApplicationFormScreenState();
}

class _ApplicationFormScreenState
    extends ConsumerState<ApplicationFormScreen> {
  LicenseType _selectedType = LicenseType.lightVehicle;
  final _mobileCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();
  bool _decAccurate = false;
  bool _decBiometric = false;
  bool _decMedical = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(sessionProvider);
    _selectedType = s.licenseType ?? LicenseType.lightVehicle;
    _mobileCtrl.text = s.mobileNumber ?? '';
    _emergencyCtrl.text = s.emergencyContact ?? '';
    _decAccurate = s.declarationAccurate;
    _decBiometric = s.declarationBiometric;
    _decMedical = s.declarationMedical;
  }

  @override
  void dispose() {
    _mobileCtrl.dispose();
    _emergencyCtrl.dispose();
    super.dispose();
  }

  bool get _canProceed =>
      _mobileCtrl.text.isNotEmpty &&
      _emergencyCtrl.text.isNotEmpty &&
      _decAccurate &&
      _decBiometric;

  void _saveAndContinue() {
    final notifier = ref.read(sessionProvider.notifier);
    notifier.setLicenseType(_selectedType);
    notifier.setMobileNumber(_mobileCtrl.text);
    notifier.setEmergencyContact(_emergencyCtrl.text);
    notifier.setDeclarations(
      accurate: _decAccurate,
      biometric: _decBiometric,
      medical: _decMedical,
    );
    context.go(AppRoutes.finalReview);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final ocr = session.ocrData;

    return KioskScaffold(
      currentStep: 3,
      footer: KioskFooter(
        leading: SecondaryButton(
          label: '← Back',
          onPressed: () => context.go(AppRoutes.ocrReview),
        ),
        trailing: PrimaryButton(
          label: 'Review →',
          onPressed: _canProceed ? _saveAndContinue : null,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        child: Row(
          children: [
            // ── Left column: personal + contact ──
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('PERSONAL INFORMATION (FROM ID)'),
                    const SizedBox(height: 12),
                    _readonlyField('Full Name', ocr?.fullName ?? '—'),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: _readonlyField('Date of Birth', ocr?.dateOfBirth ?? '—')),
                      const SizedBox(width: 12),
                      Expanded(child: _readonlyField('ID Number', ocr?.idNumber ?? '—', mono: true)),
                    ]),
                    const SizedBox(height: 10),
                    _readonlyField('Address', ocr?.address ?? '—'),
                    const SizedBox(height: 24),
                    _sectionTitle('CONTACT DETAILS'),
                    const SizedBox(height: 12),
                    _editableField(
                      label: 'Mobile Number *',
                      ctrl: _mobileCtrl,
                      hint: '+971 50 000 0000',
                      keyboard: TextInputType.phone,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    _editableField(
                      label: 'Emergency Contact *',
                      ctrl: _emergencyCtrl,
                      hint: 'Name & phone number',
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 30),
            // ── Right column: license type + declarations ──
            SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('LICENSE TYPE'),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.4,
                      physics: const NeverScrollableScrollPhysics(),
                      children: LicenseType.values.map((t) =>
                        _LicenseTypeCard(
                          type: t,
                          selected: _selectedType == t,
                          onTap: () => setState(() => _selectedType = t),
                        ),
                      ).toList(),
                    ),
                    const SizedBox(height: 24),
                    _sectionTitle('DECLARATIONS'),
                    const SizedBox(height: 12),
                    _DeclarationRow(
                      label: 'All submitted information is accurate and truthful.',
                      value: _decAccurate,
                      required: true,
                      onChange: (v) => setState(() => _decAccurate = v),
                    ),
                    _DeclarationRow(
                      label: 'I consent to biometric data collection and processing.',
                      value: _decBiometric,
                      required: true,
                      onChange: (v) => setState(() => _decBiometric = v),
                    ),
                    _DeclarationRow(
                      label: 'I have no medical conditions that impair driving.',
                      value: _decMedical,
                      onChange: (v) => setState(() => _decMedical = v),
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

  Widget _sectionTitle(String title) => Column(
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
    ],
  );

  Widget _readonlyField(String label, String value, {bool mono = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label.toUpperCase(),
          style: const TextStyle(
              fontSize: 10, letterSpacing: 2, color: AppTheme.textDim)),
      const SizedBox(height: 5),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          border: Border.all(color: AppTheme.borderSubtle),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          value,
          style: TextStyle(
            fontFamily: mono ? 'SpaceMono' : null,
            fontSize: 14, color: AppTheme.textBright,
          ),
        ),
      ),
    ],
  );

  Widget _editableField({
    required String label,
    required TextEditingController ctrl,
    String? hint,
    TextInputType? keyboard,
    Function(String)? onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label.toUpperCase(),
          style: const TextStyle(
              fontSize: 10, letterSpacing: 2, color: AppTheme.textDim)),
      const SizedBox(height: 5),
      TextField(
        controller: ctrl,
        keyboardType: keyboard,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: AppTheme.textBright),
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: AppTheme.accentPrime.withOpacity(0.04),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppTheme.accentPrime),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppTheme.accentPrime, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppTheme.accentPrime, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    ],
  );
}

class _LicenseTypeCard extends StatelessWidget {
  final LicenseType type;
  final bool selected;
  final VoidCallback onTap;

  const _LicenseTypeCard({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.accentPrime.withOpacity(0.1)
              : AppTheme.bgCard,
          border: Border.all(
            color: selected ? AppTheme.accentPrime : AppTheme.borderSubtle,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(type.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              type.label.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10, letterSpacing: 1,
                fontWeight: FontWeight.w600,
                color: selected ? AppTheme.accentPrime : AppTheme.textMid,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeclarationRow extends StatelessWidget {
  final String label;
  final bool value;
  final bool required;
  final Function(bool) onChange;

  const _DeclarationRow({
    required this.label,
    required this.value,
    this.required = false,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChange(!value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.bgCard.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 18, height: 18,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: value ? AppTheme.accentPrime : Colors.transparent,
                border: Border.all(
                  color: value ? AppTheme.accentPrime : AppTheme.textDim,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: value
                  ? const Icon(Icons.check, size: 12, color: Colors.black)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.textMid, height: 1.5),
                    ),
                  ),
                  if (required)
                    const Text(' *',
                        style: TextStyle(
                            color: AppTheme.accentDanger, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
