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

  static const Color actionGreen = Color(0xFF53D34A);
  static const Color brandGreen = Color(0xFF6BAF64);
  static const Color activeBg = Color(0xFFD9F8D8);
  static const Color activeFg = Color(0xFF3EA63B);

  static const Color pageBg = Color(0xFFE6E6E6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE5E7EB);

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

/// Real MySLT #0055A2 top header with ring and diagonal stripe accents.
class ServiceVacationTopBar extends StatelessWidget {
  const ServiceVacationTopBar({
    super.key,
    required this.onNotificationTap,
    required this.onProfileTap,
  });

  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      color: ServiceVacationColors.blue,
      child: ClipRect(
        child: Stack(
          children: [
            // Decorative ring in top right (matches Complaint header)
            Positioned(
              right: 48,
              top: topInset - 14,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ServiceVacationColors.lightStripe
                        .withValues(alpha: 0.7),
                    width: 8,
                  ),
                ),
              ),
            ),
            // Decorative light-blue diagonal stripe in top right
            Positioned(
              right: 8,
              top: topInset + 4,
              child: Transform.rotate(
                angle: -0.95,
                child: Container(
                  width: 56,
                  height: 7,
                  decoration: BoxDecoration(
                    color: ServiceVacationColors.lightStripe
                        .withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            // Decorative left bottom green accent dot & stripes
            Positioned(
              left: 10,
              bottom: 6,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: ServiceVacationColors.brandGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: 34,
              bottom: 2,
              child: Transform.rotate(
                angle: -0.9,
                child: Container(
                  width: 30,
                  height: 6,
                  decoration: BoxDecoration(
                    color: ServiceVacationColors.lightStripe
                        .withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, topInset + 10, 12, 14),
              child: Row(
                children: [
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CustomPaint(painter: _WhiteBrandStripesPainter()),
                  ),
                  const SizedBox(width: 8),
                  RichText(
                    text: TextSpan(
                      style: AppTextStyles.titleLarge.copyWith(
                        fontSize: 20,
                        letterSpacing: -0.3,
                        color: AppColors.textOnPrimary,
                      ),
                      children: const [
                        TextSpan(
                          text: 'My',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        TextSpan(
                          text: 'SLT',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onNotificationTap,
                    tooltip: 'Notifications',
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.textOnPrimary,
                          size: 24,
                        ),
                        Positioned(
                          top: 1,
                          right: 1,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ServiceVacationColors.blue,
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onProfileTap,
                    tooltip: 'Profile',
                    icon: const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.textOnPrimary,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WhiteBrandStripesPainter extends CustomPainter {
  const _WhiteBrandStripesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final whitePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final greenPaint = Paint()
      ..color = ServiceVacationColors.brandGreen
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.45, 3),
      Offset(4, size.height * 0.62),
      whitePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.78, 5),
      Offset(6, size.height * 0.92),
      greenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sub-header with rounded back button and page title.
class ServiceVacationSubHeader extends StatelessWidget {
  const ServiceVacationSubHeader({
    super.key,
    required this.title,
    required this.onBack,
  });

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: ServiceVacationColors.surface,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: ServiceVacationColors.borderBlue),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: ServiceVacationColors.blue,
                size: 24,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          title,
          style: AppTextStyles.headlineSmall.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: ServiceVacationColors.headingBlue,
          ),
        ),
      ],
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
                      : const Color(0xFFCBD5E1),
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
        color:
            highlighted ? ServiceVacationColors.blue : ServiceVacationColors.surface,
        border: Border.all(
          color: highlighted
              ? ServiceVacationColors.blue
              : const Color(0xFFBFC9D6),
          width: 1.4,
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
