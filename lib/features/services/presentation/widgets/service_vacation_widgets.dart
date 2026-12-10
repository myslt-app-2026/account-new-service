import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

/// Real MySLT app colour palette sampled from the production screenshots.
abstract final class ServiceVacationColors {
  static const Color blue = Color(0xFF0055A2);
  static const Color blueActive = Color(0xFF03529F);
  static const Color headingBlue = Color(0xFF245283);
  static const Color skyBlue = Color(0xFF3199EE);
  static const Color lightStripe = Color(0xFF75B0DC);
  static const Color headerTint = Color(0xFFCADCF0);
  static const Color softBlue = Color(0xFFEEF5FF);
  static const Color borderBlue = Color(0xFFDCF1FF);

  // Sampled outline colors from Home pill (#285880) and Top Picks tiles (#6B85A0 / #89A3BA)
  static const Color outlinePrimary = Color(0xFF285880);
  static const Color outlineTile = Color(0xFF6B85A0);
  static const Color outlineMuted = Color(0xFF89A3BA);

  static const Color actionGreen = Color(0xFF53D34A);
  static const Color brandGreen = Color(0xFF6BAF64);
  static const Color activeBg = Color(0xFFD9F8D8);
  static const Color activeFg = Color(0xFF3EA63B);

  static const Color pageBg = Color(0xFFF5F8FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFDCE6F2);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
}

/// User details collected in Step 1 of the Service Vacation flow.
class ServiceVacationDraft {
  const ServiceVacationDraft({
    required this.telephone,
    required this.customerName,
    required this.address,
    required this.nicOrBr,
    required this.mobile,
    required this.email,
  });

  final String telephone;
  final String customerName;
  final String address;
  final String nicOrBr;
  final String mobile;
  final String email;
}

/// Combined state carried across Steps 4–6 of the Service Vacation flow.
class ServiceVacationFlowData {
  const ServiceVacationFlowData({
    this.draft,
    this.selectedServices = const [],
    this.deactivationDate,
    this.resumeDate,
    this.outstandingBalance,
  });

  final ServiceVacationDraft? draft;
  final List<String> selectedServices;
  final DateTime? deactivationDate;
  final DateTime? resumeDate;
  final double? outstandingBalance;
}

/// Clean MySLT #0055A2 sub-page header matching the production Complaint bar.
class ServiceVacationTopBar extends StatelessWidget {
  const ServiceVacationTopBar({
    super.key,
    required this.title,
    required this.onBack,
  });

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ServiceVacationColors.blue,
            ServiceVacationColors.blueActive,
          ],
        ),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            // Top-right hollow ring & angled light-blue stripes
            Positioned(
              right: 54,
              top: topInset - 14,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ServiceVacationColors.lightStripe
                        .withValues(alpha: 0.72),
                    width: 7,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 8,
              top: topInset + 2,
              child: Transform.rotate(
                angle: -0.95,
                child: Container(
                  width: 52,
                  height: 7,
                  decoration: BoxDecoration(
                    color: ServiceVacationColors.lightStripe
                        .withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 48,
              bottom: -2,
              child: Transform.rotate(
                angle: -0.95,
                child: Container(
                  width: 42,
                  height: 6,
                  decoration: BoxDecoration(
                    color: ServiceVacationColors.lightStripe
                        .withValues(alpha: 0.50),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            // Bottom-left green dot & diagonal MySLT brand stripes
            Positioned(
              left: 10,
              bottom: 6,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: ServiceVacationColors.brandGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: -4,
              child: Transform.rotate(
                angle: -0.95,
                child: Container(
                  width: 34,
                  height: 6,
                  decoration: BoxDecoration(
                    color: ServiceVacationColors.brandGreen
                        .withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 44,
              bottom: -2,
              child: Transform.rotate(
                angle: -0.95,
                child: Container(
                  width: 28,
                  height: 6,
                  decoration: BoxDecoration(
                    color: ServiceVacationColors.skyBlue
                        .withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(4, topInset + 4, 12, 10),
              child: SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: onBack,
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: AppColors.textOnPrimary,
                          size: 26,
                        ),
                        label: const Text(
                          'Back',
                          style: TextStyle(
                            color: AppColors.textOnPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          minimumSize: const Size(48, 40),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 84),
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.textOnPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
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
}

/// 6-step horizontal stepper with checked completed steps and active highlight.
class ServiceVacationStepper extends StatelessWidget {
  const ServiceVacationStepper({
    super.key,
    required this.currentStep,
    this.totalSteps = 6,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          for (var step = 1; step <= totalSteps; step++) ...[
            _StepCircle(
              number: step,
              isActive: step == currentStep,
              isDone: step < currentStep,
            ),
            if (step < totalSteps)
              Expanded(
                child: Container(
                  height: 1.8,
                  color: step < currentStep
                      ? ServiceVacationColors.blue
                      : ServiceVacationColors.outlineMuted,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.number,
    required this.isActive,
    required this.isDone,
  });

  final int number;
  final bool isActive;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final highlighted = isActive || isDone;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted
            ? ServiceVacationColors.blue
            : ServiceVacationColors.surface,
        border: Border.all(
          color: highlighted
              ? ServiceVacationColors.blue
              : ServiceVacationColors.outlineTile,
          width: 1.5,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: ServiceVacationColors.blue.withValues(alpha: 0.25),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: isDone
          ? const Icon(Icons.check, size: 15, color: AppColors.textOnPrimary)
          : Text(
              '$number',
              style: TextStyle(
                fontSize: 13,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
                color: highlighted
                    ? AppColors.textOnPrimary
                    : ServiceVacationColors.textSecondary,
              ),
            ),
    );
  }
}

/// Section title with leading MySLT vertical accent bar and optional subtitle.
class ServiceVacationSectionHeader extends StatelessWidget {
  const ServiceVacationSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: subtitle != null ? 38 : 22,
          decoration: BoxDecoration(
            color: ServiceVacationColors.blue,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.headlineMedium.copyWith(
                fontSize: subtitle != null ? 20 : 18,
                fontWeight: FontWeight.w700,
                color: ServiceVacationColors.headingBlue,
                height: 1.2,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 13,
                  color: ServiceVacationColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Pinned bottom CTA button in MySLT Action Green (#53D34A).
class ServiceVacationBottomButton extends StatelessWidget {
  const ServiceVacationBottomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.showArrow = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Container(
      decoration: const BoxDecoration(
        color: ServiceVacationColors.surface,
        border: Border(top: BorderSide(color: ServiceVacationColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(28),
            child: Ink(
              height: 54,
              decoration: BoxDecoration(
                color: enabled
                    ? ServiceVacationColors.actionGreen
                    : AppColors.textDisabled,
                borderRadius: BorderRadius.circular(28),
                boxShadow: enabled
                    ? [
                        BoxShadow(
                          color: ServiceVacationColors.actionGreen
                              .withValues(alpha: 0.30),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: InkWell(
                onTap: onPressed,
                borderRadius: BorderRadius.circular(28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textOnPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (showArrow) ...[
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.textOnPrimary,
                        size: 20,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Label-value row used inside Service Vacation confirmation dialogs.
class ServiceVacationSummaryLine extends StatelessWidget {
  const ServiceVacationSummaryLine(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: ServiceVacationColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall.copyWith(
                color: ServiceVacationColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
