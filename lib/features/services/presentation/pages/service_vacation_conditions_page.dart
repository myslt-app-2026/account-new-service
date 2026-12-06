import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';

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
      backgroundColor: ServiceVacationColors.surface,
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
                    color: ServiceVacationColors.divider,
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
                      color: ServiceVacationColors.softBlue,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ServiceVacationColors.borderBlue,
                      ),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: ServiceVacationColors.blue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Service Vacation Terms & Conditions',
                      style: AppTextStyles.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: ServiceVacationColors.headingBlue,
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
                          color: ServiceVacationColors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          terms[index],
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 13,
                            color: ServiceVacationColors.textPrimary,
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
                    backgroundColor: ServiceVacationColors.actionGreen,
                    foregroundColor: AppColors.textOnPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    'I Understand',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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
      backgroundColor: ServiceVacationColors.pageBg,
      body: Column(
        children: [
          ServiceVacationTopBar(
            title: 'Service Vacation',
            onBack: () => _navigateBack(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _HeroOverviewCard(),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ServiceVacationColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: ServiceVacationColors.outlineTile,
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Before you apply',
                          style: AppTextStyles.headlineMedium.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: ServiceVacationColors.headingBlue,
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0; i < _conditions.length; i++) ...[
                          _ConditionRow(data: _conditions[i]),
                          if (i < _conditions.length - 1)
                            const SizedBox(height: 14),
                        ],
                        const SizedBox(height: 18),
                        _TermsRow(onTap: () => _showTermsSheet(context)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ServiceVacationBottomButton(
        label: 'Start Application',
        onPressed: () => context.push(AppRoutes.serviceVacationApply),
      ),
    );
  }
}

class _HeroOverviewCard extends StatelessWidget {
  const _HeroOverviewCard();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Hero blue background (#0055A2) sitting behind the top of the summary card
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: 72,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: ServiceVacationColors.blue,
              ),
              child: CustomPaint(
                painter: _VacationScenicPainter(),
              ),
            ),
          ),
        ),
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
                            color:
                                AppColors.textOnPrimary.withValues(alpha: 0.92),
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
              decoration: BoxDecoration(
                color: ServiceVacationColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: ServiceVacationColors.outlinePrimary,
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: ServiceVacationColors.blue.withValues(alpha: 0.10),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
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
                              color: ServiceVacationColors.textPrimary,
                              height: 1.35,
                            ),
                            children: const [
                              TextSpan(
                                text:
                                    'Going away? Pause Broadband, PEO TV and Voice for ',
                              ),
                              TextSpan(
                                text: 'up to 4 months.',
                                style: TextStyle(
                                  color: ServiceVacationColors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Telephone line rental is still charged while services are paused.',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 12.2,
                            color: ServiceVacationColors.textSecondary,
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
            color: ServiceVacationColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ServiceVacationColors.outlineTile,
              width: 1.3,
            ),
          ),
          child: Icon(
            data.icon,
            color: ServiceVacationColors.blue,
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 7),
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: ServiceVacationColors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data.title,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: ServiceVacationColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                if (data.subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 14, top: 3),
                    child: Text(
                      data.subtitle!,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12.5,
                        color: ServiceVacationColors.textSecondary,
                        height: 1.38,
                      ),
                    ),
                  ),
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
      color: ServiceVacationColors.softBlue,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: ServiceVacationColors.outlinePrimary,
              width: 1.4,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.description_outlined,
                color: ServiceVacationColors.blue,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Terms & Conditions',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: ServiceVacationColors.blue,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: ServiceVacationColors.blue,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Custom illustration painters ──────────────────────────────────────────

class _VacationScenicPainter extends CustomPainter {
  const _VacationScenicPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stripeLight = Paint()
      ..color = ServiceVacationColors.lightStripe.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = ServiceVacationColors.lightStripe.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    final greenAccent = Paint()
      ..color = ServiceVacationColors.brandGreen.withValues(alpha: 0.75)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    // Top-right MySLT ring & diagonal stripe motif
    canvas.drawCircle(
      Offset(size.width * 0.86, 12),
      24,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.56, size.height * 0.58),
      28,
      stripeLight,
    );
    canvas.drawLine(
      Offset(10, size.height * 0.62),
      Offset(42, size.height * 0.38),
      greenAccent,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CalendarPausePainter extends CustomPainter {
  const _CalendarPausePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.88),
        width: size.width * 0.84,
        height: 14,
      ),
      Paint()..color = ServiceVacationColors.skyBlue.withValues(alpha: 0.30),
    );

    canvas.save();
    canvas.translate(size.width * 0.45, size.height * 0.46);
    canvas.rotate(-0.1);

    final calRect = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * 0.62,
      height: size.height * 0.64,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        calRect.shift(const Offset(3, 4)),
        const Radius.circular(11),
      ),
      Paint()..color = ServiceVacationColors.blueActive.withValues(alpha: 0.45),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(calRect, const Radius.circular(11)),
      Paint()..color = ServiceVacationColors.surface,
    );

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
      Paint()..color = ServiceVacationColors.skyBlue,
    );

    final ringPaint = Paint()
      ..color = ServiceVacationColors.blue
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

    final cellPaint = Paint()..color = ServiceVacationColors.borderBlue;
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

    final badgeCenter = Offset(size.width * 0.72, size.height * 0.67);
    canvas.drawCircle(
      badgeCenter,
      19,
      Paint()..color = ServiceVacationColors.surface,
    );
    canvas.drawCircle(
      badgeCenter,
      16,
      Paint()..color = ServiceVacationColors.actionGreen,
    );

    final barPaint = Paint()
      ..color = ServiceVacationColors.surface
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
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.85),
        width: size.width * 0.94,
        height: 16,
      ),
      Paint()..color = ServiceVacationColors.borderBlue,
    );

    final primaryFill = Paint()..color = ServiceVacationColors.blue;
    final darkFill = Paint()..color = ServiceVacationColors.headingBlue;
    final skyFill = Paint()..color = ServiceVacationColors.skyBlue;

    // 1. PEO TV monitor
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
      skyFill,
    );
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

    // 2. Wi-Fi router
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
    final antennaPaint = Paint()
      ..color = ServiceVacationColors.headingBlue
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
    final dotPaint = Paint()..color = ServiceVacationColors.actionGreen;
    canvas.drawCircle(
      Offset(routerRect.left + 9, routerRect.center.dy),
      1.6,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(routerRect.left + 15, routerRect.center.dy),
      1.6,
      dotPaint,
    );
    final wifiPaint = Paint()
      ..color = ServiceVacationColors.skyBlue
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

    // 3. Landline Telephone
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
