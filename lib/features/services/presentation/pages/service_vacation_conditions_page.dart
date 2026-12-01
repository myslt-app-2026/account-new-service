import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/router/app_router.dart';

/// Intro and conditions screen shown before starting a Service Vacation request.
class ServiceVacationConditionsPage extends StatelessWidget {
  const ServiceVacationConditionsPage({super.key});

  static const _conditions = <_ConditionData>[
    _ConditionData(
      icon: Icons.person_outline_rounded,
      title: 'Only the registered owner can apply.',
      subtitle:
          'Verification is done with an OTP sent to the SLT-registered mobile number.',
    ),
    _ConditionData(
      icon: Icons.calendar_month_outlined,
      title: 'Services can be paused for up to 4 months, once a year.',
      subtitle: 'They will resume automatically on the selected date.',
    ),
    _ConditionData(
      icon: Icons.description_outlined,
      title: 'Any outstanding bill must be settled before the vacation starts.',
    ),
    _ConditionData(
      icon: Icons.layers_outlined,
      title: 'Line rental is still charged for Megaline and SLT Fibre.',
      subtitle:
          'Broadband and PEO TV rentals are waived during the vacation period.',
    ),
    _ConditionData(
      icon: Icons.toll_outlined,
      title:
          'A one-time Rs. 500 admin fee + government taxes will be added to your next bill with the voice rental.',
      subtitle: 'This fee is not refunded once the vacation starts.',
    ),
  ];

  void _navigateBack(BuildContext context) {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(AppRoutes.services);
    }
  }

  void _showNotificationsSheet(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No new notifications for your SLT account.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAccountSheet(BuildContext context) {
    final user = MockData.currentUser;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.dividerLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: AppColors.navActiveBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Account: ${user.accountNumber} • ${user.mobile}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'OTP verification for Service Vacation will be sent to your registered mobile number.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTermsSheet(BuildContext context) {
    const terms = [
      'Service Vacation is available only to the registered SLT account owner upon successful OTP verification.',
      'Eligible Broadband, PEO TV, and Voice services may be temporarily paused for a maximum of 4 months once per calendar year.',
      'All outstanding bills and overdue balances must be settled prior to the vacation start date.',
      'Standard telephone line rental for Megaline and SLT Fibre connections continues to apply during the pause period; Broadband and PEO TV package rentals are waived.',
      'A one-time administrative fee of Rs. 500 plus applicable government taxes will be billed with the next invoice and is non-refundable once the vacation begins.',
      'Services resume automatically on the selected vacation end date.',
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.dividerLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.navActiveBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Service Vacation Terms & Conditions',
                      style: AppTextStyles.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.48,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: terms.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, index) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${index + 1}.',
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          terms[index],
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'I Understand',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopAppHeader(
              onBack: () => _navigateBack(context),
              onNotificationTap: () => _showNotificationsSheet(context),
              onProfileTap: () => _showAccountSheet(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _HeroOverviewCard(),
                    const SizedBox(height: 22),
                    Text(
                      'Before you apply',
                      style: AppTextStyles.headlineMedium.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (var i = 0; i < _conditions.length; i++) ...[
                      _ConditionRow(data: _conditions[i]),
                      if (i < _conditions.length - 1)
                        const SizedBox(height: 14),
                    ],
                    const SizedBox(height: 20),
                    _TermsRow(onTap: () => _showTermsSheet(context)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _StartApplicationBar(
        onStart: () => context.push(AppRoutes.serviceVacationApply),
      ),
    );
  }
}

class _TopAppHeader extends StatelessWidget {
  const _TopAppHeader({
    required this.onBack,
    required this.onNotificationTap,
    required this.onProfileTap,
  });

  final VoidCallback onBack;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          _HeaderIconButton(
            icon: Icons.chevron_left_rounded,
            iconSize: 24,
            tooltip: 'Back',
            onTap: onBack,
          ),
          const SizedBox(width: 12),
          const _MySltBrandLogo(),
          const Spacer(),
          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            showBadge: true,
            onTap: onNotificationTap,
          ),
          const SizedBox(width: 10),
          _HeaderIconButton(
            icon: Icons.person_outline_rounded,
            tooltip: 'Account',
            onTap: onProfileTap,
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.iconSize = 21,
    this.showBadge = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final double iconSize;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDCE6F2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: iconSize, color: AppColors.textPrimary),
                if (showBadge)
                  Positioned(
                    top: 9,
                    right: 9,
                    child: Container(
                      width: 7.5,
                      height: 7.5,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MySltBrandLogo extends StatelessWidget {
  const _MySltBrandLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 24,
          height: 26,
          child: CustomPaint(painter: _SltStripesPainter()),
        ),
        const SizedBox(width: 6),
        RichText(
          text: TextSpan(
            style: AppTextStyles.titleLarge.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
            children: const [
              TextSpan(
                text: 'My',
                style: TextStyle(color: AppColors.primary),
              ),
              TextSpan(
                text: 'SLT',
                style: TextStyle(color: Color(0xFF2FA84F)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroOverviewCard extends StatelessWidget {
  const _HeroOverviewCard();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Hero blue background that sits behind the top part of the summary card
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: 72,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0370D7),
                    AppColors.primary,
                    AppColors.primaryDark,
                  ],
                ),
              ),
              child: const CustomPaint(
                painter: _VacationScenicPainter(),
              ),
            ),
          ),
        ),
        // Foreground column: hero header text/illustration + connected summary card
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 16, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Service Vacation',
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: AppColors.textOnPrimary,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Temporarily pause your SLT services when you're away.",
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textOnPrimary.withValues(alpha: 0.92),
                            fontSize: 13.5,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const SizedBox(
                    width: 102,
                    height: 92,
                    child: CustomPaint(
                      painter: _CalendarPausePainter(),
                    ),
                  ),
                ],
              ),
            ),
            // Summary card overlapping the bottom of the blue hero
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF6FAFF),
                    Color(0xFFFFFFFF),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFDCE6F2)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: AppTextStyles.titleSmall.copyWith(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.35,
                            ),
                            children: const [
                              TextSpan(
                                text:
                                    'Going away? Pause Broadband, PEO TV and Voice for ',
                              ),
                              TextSpan(
                                text: 'up to 4 months.',
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Telephone line rental is still charged while services are paused.',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 12.2,
                            color: AppColors.textSecondary,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  const SizedBox(
                    width: 106,
                    height: 88,
                    child: CustomPaint(
                      painter: _DevicesIllustrationPainter(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ConditionData {
  const _ConditionData({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
}

class _ConditionRow extends StatelessWidget {
  const _ConditionRow({required this.data});

  final _ConditionData data;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.navActiveBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0ECFA)),
          ),
          child: Icon(
            data.icon,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
                if (data.subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    data.subtitle!,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.38,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.navActiveBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDCE6F2)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.description_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Terms & Conditions',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartApplicationBar extends StatelessWidget {
  const _StartApplicationBar({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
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
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: AppColors.headerGradient,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: InkWell(
                onTap: onStart,
                borderRadius: BorderRadius.circular(28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Start Application',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textOnPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.textOnPrimary,
                      size: 20,
                    ),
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

// ─── Custom vector brand & illustration painters ───────────────────────────

class _SltStripesPainter extends CustomPainter {
  const _SltStripesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bluePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.tealDark, AppColors.primary],
      ).createShader(Offset.zero & size)
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    final greenPaint = Paint()
      ..color = const Color(0xFF2FA84F)
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.42, 3),
      Offset(4, size.height * 0.62),
      bluePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, 6),
      Offset(6, size.height * 0.92),
      bluePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.88, size.height * 0.42),
      Offset(size.width * 0.42, size.height - 2),
      greenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _VacationScenicPainter extends CustomPainter {
  const _VacationScenicPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final softLight = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;

    final softDark = Paint()
      ..color = AppColors.primaryDark.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    // Gentle top wave highlight
    final topWave = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.24)
      ..quadraticBezierTo(
        size.width * 0.62,
        size.height * 0.04,
        size.width * 0.28,
        size.height * 0.16,
      )
      ..quadraticBezierTo(
        size.width * 0.12,
        size.height * 0.22,
        0,
        size.height * 0.14,
      )
      ..close();
    canvas.drawPath(topWave, softLight);

    // Subtle palm silhouette accent on the right
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.22),
      44,
      softLight,
    );
    canvas.drawCircle(
      Offset(size.width * 0.56, size.height * 0.58),
      26,
      softDark,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CalendarPausePainter extends CustomPainter {
  const _CalendarPausePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Ground shadow oval
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.88),
        width: size.width * 0.84,
        height: 14,
      ),
      Paint()..color = AppColors.teal.withValues(alpha: 0.28),
    );

    // Tilted calendar card
    canvas.save();
    canvas.translate(size.width * 0.45, size.height * 0.46);
    canvas.rotate(-0.1);

    final calRect = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * 0.62,
      height: size.height * 0.64,
    );

    // Calendar body shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        calRect.shift(const Offset(3, 4)),
        const Radius.circular(11),
      ),
      Paint()..color = AppColors.primaryDark.withValues(alpha: 0.35),
    );

    // Calendar white card
    canvas.drawRRect(
      RRect.fromRectAndRadius(calRect, const Radius.circular(11)),
      Paint()..color = Colors.white,
    );

    // Calendar top blue header
    final headerRect = Rect.fromLTWH(
      calRect.left,
      calRect.top,
      calRect.width,
      calRect.height * 0.28,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        headerRect,
        topLeft: const Radius.circular(11),
        topRight: const Radius.circular(11),
      ),
      Paint()..color = AppColors.tealDark,
    );

    // Binding rings
    final ringPaint = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final rx = calRect.left + calRect.width * (0.2 + i * 0.2);
      canvas.drawLine(
        Offset(rx, calRect.top - 4),
        Offset(rx, calRect.top + 5),
        ringPaint,
      );
    }

    // Calendar grid cells
    final cellPaint = Paint()..color = const Color(0xFFD8E8FA);
    const cols = 3;
    const rows = 2;
    final cellW = calRect.width * 0.18;
    final cellH = calRect.height * 0.16;
    final startX = calRect.left + calRect.width * 0.14;
    final startY = calRect.top + calRect.height * 0.40;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              startX + c * (cellW + 5),
              startY + r * (cellH + 5),
              cellW,
              cellH,
            ),
            const Radius.circular(3),
          ),
          cellPaint,
        );
      }
    }
    canvas.restore();

    // Pause circle badge overlapping bottom-right
    final badgeCenter = Offset(size.width * 0.72, size.height * 0.67);
    canvas.drawCircle(
      badgeCenter,
      19,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      badgeCenter,
      16,
      Paint()..color = AppColors.tealDark,
    );

    final barPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(badgeCenter.dx - 4.2, badgeCenter.dy - 6),
      Offset(badgeCenter.dx - 4.2, badgeCenter.dy + 6),
      barPaint,
    );
    canvas.drawLine(
      Offset(badgeCenter.dx + 4.2, badgeCenter.dy - 6),
      Offset(badgeCenter.dx + 4.2, badgeCenter.dy + 6),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DevicesIllustrationPainter extends CustomPainter {
  const _DevicesIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Platform oval
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.85),
        width: size.width * 0.94,
        height: 16,
      ),
      Paint()..color = const Color(0xFFE1EEFC),
    );

    final primaryFill = Paint()..color = AppColors.primary;
    final darkFill = Paint()..color = AppColors.primaryDark;
    final cyanFill = Paint()..color = AppColors.tealDark;

    // 1. PEO TV monitor (center-back)
    final tvRect = Rect.fromLTWH(
      size.width * 0.30,
      size.height * 0.14,
      size.width * 0.50,
      size.height * 0.42,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tvRect, const Radius.circular(6)),
      darkFill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tvRect.deflate(3), const Radius.circular(4)),
      cyanFill,
    );
    // TV stand
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(tvRect.center.dx, tvRect.bottom + 4),
        width: 8,
        height: 8,
      ),
      darkFill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(tvRect.center.dx, tvRect.bottom + 8),
          width: 24,
          height: 4,
        ),
        const Radius.circular(2),
      ),
      darkFill,
    );
    // Play badge inside TV
    final playCenter = tvRect.center;
    canvas.drawCircle(
      playCenter,
      9,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final tri = Path()
      ..moveTo(playCenter.dx - 2.5, playCenter.dy - 4)
      ..lineTo(playCenter.dx + 4.5, playCenter.dy)
      ..lineTo(playCenter.dx - 2.5, playCenter.dy + 4)
      ..close();
    canvas.drawPath(tri, Paint()..color = Colors.white);

    // 2. Wi-Fi router (bottom-left)
    final routerRect = Rect.fromLTWH(
      size.width * 0.06,
      size.height * 0.66,
      size.width * 0.36,
      size.height * 0.15,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(routerRect, const Radius.circular(4)),
      primaryFill,
    );
    // Antennas
    final antennaPaint = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(routerRect.left + 6, routerRect.top),
      Offset(routerRect.left + 6, routerRect.top - 16),
      antennaPaint,
    );
    canvas.drawLine(
      Offset(routerRect.right - 6, routerRect.top),
      Offset(routerRect.right - 6, routerRect.top - 14),
      antennaPaint,
    );
    // Router indicator dots
    final dotPaint = Paint()..color = AppColors.lime;
    canvas.drawCircle(Offset(routerRect.left + 9, routerRect.center.dy), 1.6, dotPaint);
    canvas.drawCircle(Offset(routerRect.left + 15, routerRect.center.dy), 1.6, dotPaint);
    // Wi-Fi arcs above router
    final wifiPaint = Paint()
      ..color = AppColors.tealDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final wifiOrigin = Offset(routerRect.center.dx, routerRect.top - 3);
    canvas.drawArc(
      Rect.fromCircle(center: wifiOrigin, radius: 13),
      -2.35,
      1.55,
      false,
      wifiPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: wifiOrigin, radius: 8),
      -2.35,
      1.55,
      false,
      wifiPaint,
    );

    // 3. Landline Telephone (bottom-right)
    final phoneBase = Rect.fromLTWH(
      size.width * 0.56,
      size.height * 0.58,
      size.width * 0.36,
      size.height * 0.24,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(phoneBase, const Radius.circular(5)),
      primaryFill,
    );
    // Handset
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          phoneBase.left + 3,
          phoneBase.top - 6,
          10,
          phoneBase.height + 6,
        ),
        const Radius.circular(5),
      ),
      darkFill,
    );
    // Keypad dots
    final keyPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 3; c++) {
        canvas.drawCircle(
          Offset(phoneBase.left + 19 + c * 5.2, phoneBase.top + 8 + r * 5.2),
          1.4,
          keyPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
