import 'package:flutter/material.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';

const _steps = [
  'Language',
  'Face',
  'ID Scan',
  'Form',
  'Review',
  'Submit',
];

class StepProgressBar extends StatelessWidget {
  /// 0-based index of the current step
  final int currentStep;

  const StepProgressBar({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: const BoxDecoration(
        color: Color(0x99080D1A),
        border: Border(
          bottom: BorderSide(color: AppTheme.borderSubtle),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        children: [
          for (int i = 0; i < _steps.length; i++) ...[
            _StepChip(
              index: i,
              label: _steps[i],
              status: i < currentStep
                  ? _StepStatus.done
                  : i == currentStep
                      ? _StepStatus.active
                      : _StepStatus.idle,
            ),
            if (i < _steps.length - 1)
              _StepConnector(done: i < currentStep),
          ],
        ],
      ),
    );
  }
}

enum _StepStatus { idle, active, done }

class _StepChip extends StatelessWidget {
  final int index;
  final String label;
  final _StepStatus status;

  const _StepChip({
    required this.index,
    required this.label,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      _StepStatus.done   => AppTheme.accentSuccess,
      _StepStatus.active => AppTheme.accentPrime,
      _StepStatus.idle   => AppTheme.textDim,
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 22, height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color),
            color: status == _StepStatus.active
                ? AppTheme.accentPrime
                : status == _StepStatus.done
                    ? AppTheme.accentSuccess
                    : Colors.transparent,
            boxShadow: status != _StepStatus.idle
                ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 10)]
                : null,
          ),
          child: Center(
            child: status == _StepStatus.done
                ? const Icon(Icons.check, size: 13, color: Colors.black)
                : Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: status == _StepStatus.active
                          ? Colors.black
                          : color,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
          child: Text(label.toUpperCase()),
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  final bool done;
  const _StepConnector({required this.done});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 1,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: done
            ? AppTheme.accentSuccess.withOpacity(0.4)
            : AppTheme.borderSubtle,
      ),
    );
  }
}
