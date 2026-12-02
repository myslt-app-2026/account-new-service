import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';

/// Step 2 of 6 for Service Vacation: select services to pause during vacation.
class ServiceVacationStep2Page extends StatefulWidget {
  const ServiceVacationStep2Page({super.key, this.draft});

  final ServiceVacationDraft? draft;

  @override
  State<ServiceVacationStep2Page> createState() =>
      _ServiceVacationStep2PageState();
}

class _ServiceVacationStep2PageState extends State<ServiceVacationStep2Page> {
  static const _options = <_ServicePauseOption>[
    _ServicePauseOption(
      id: 'Voice',
      title: 'Voice',
      subtitle: 'Line rental still charged for Megaline & SLT Fibre',
      subtitleColor: AppColors.warningText,
      icon: Icons.call_outlined,
    ),
    _ServicePauseOption(
      id: 'Broadband',
      title: 'Broadband',
      subtitle: 'Rental waived during vacation',
      subtitleColor: ServiceVacationColors.activeFg,
      icon: Icons.wifi_rounded,
    ),
    _ServicePauseOption(
      id: 'PEO TV',
      title: 'PEO TV',
      subtitle: 'Rental waived during vacation',
      subtitleColor: ServiceVacationColors.activeFg,
      icon: Icons.tv_outlined,
    ),
  ];

  final Set<String> _selectedIds = {};

  void _navigateBack() {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(AppRoutes.serviceVacationApply);
    }
  }

  void _toggleService(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _handleContinue() {
    if (_selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one service to pause.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final selectedOrdered = _options
        .where((o) => _selectedIds.contains(o.id))
        .map((o) => o.title)
        .toList();
    final draft = widget.draft;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: ServiceVacationColors.activeFg,
              size: 26,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Services Selected',
                style: AppTextStyles.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step 2 of 6 selection is ready to continue.',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 13,
                color: ServiceVacationColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            ServiceVacationSummaryLine(
              'Services',
              selectedOrdered.join(', '),
            ),
            if (draft != null) ...[
              ServiceVacationSummaryLine('Telephone', draft.telephone),
              ServiceVacationSummaryLine('Name', draft.customerName),
              ServiceVacationSummaryLine('Mobile', draft.mobile),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Edit'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(AppRoutes.services);
            },
            style: FilledButton.styleFrom(
              backgroundColor: ServiceVacationColors.actionGreen,
              foregroundColor: AppColors.textOnPrimary,
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _selectedIds.length;
    final buttonLabel = selectedCount == 0
        ? 'Continue'
        : 'Continue · $selectedCount selected';

    return Scaffold(
      backgroundColor: ServiceVacationColors.pageBg,
      body: Column(
        children: [
          ServiceVacationTopBar(
            onNotificationTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications for your SLT account.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            onProfileTap: _navigateBack,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ServiceVacationSubHeader(
                    title: 'Service Vacation',
                    onBack: _navigateBack,
                  ),
                  const SizedBox(height: 14),
                  const ServiceVacationStepper(currentStep: 2),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 2 / 6,
                      minHeight: 4,
                      backgroundColor: Color(0xFFD0D8E2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ServiceVacationColors.skyBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ServiceVacationSectionHeader(
                    title: 'Services to pause',
                    subtitle: 'Step 2 of 6',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Select one or more services to deactivate during your vacation.',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 13.5,
                      color: ServiceVacationColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < _options.length; i++) ...[
                    _ServiceOptionCard(
                      option: _options[i],
                      selected: _selectedIds.contains(_options[i].id),
                      onTap: () => _toggleService(_options[i].id),
                    ),
                    if (i < _options.length - 1) const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 18),
                  const _RentalWaiverNote(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ServiceVacationBottomButton(
        label: buttonLabel,
        onPressed: _handleContinue,
        showArrow: selectedCount == 0,
      ),
    );
  }
}

class _ServicePauseOption {
  const _ServicePauseOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.subtitleColor,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final IconData icon;
}

class _ServiceOptionCard extends StatelessWidget {
  const _ServiceOptionCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _ServicePauseOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: ServiceVacationColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? ServiceVacationColors.blue
                  : ServiceVacationColors.borderBlue,
              width: selected ? 1.8 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? ServiceVacationColors.blue.withValues(alpha: 0.10)
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: selected ? 12 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: ServiceVacationColors.softBlue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ServiceVacationColors.borderBlue),
                ),
                child: Icon(
                  option.icon,
                  color: selected
                      ? ServiceVacationColors.blue
                      : ServiceVacationColors.headingBlue,
                  size: 23,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ServiceVacationColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      option.subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: option.subtitleColor,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: selected
                      ? ServiceVacationColors.blue
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: selected
                        ? ServiceVacationColors.blue
                        : const Color(0xFF94A3B8),
                    width: 1.6,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        color: AppColors.textOnPrimary,
                        size: 16,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RentalWaiverNote extends StatelessWidget {
  const _RentalWaiverNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              color: AppColors.warningText,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Only Broadband and PEO TV rentals are waived. Telephone line rental continues for Megaline and SLT Fibre connections.',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 12.8,
                color: const Color(0xFF784B14),
                height: 1.42,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
