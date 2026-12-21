import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';
import 'service_vacation_balance_page.dart';

/// Step 3 of 6 for Service Vacation: select deactivation and resume dates.
class ServiceVacationPeriodPage extends StatefulWidget {
  const ServiceVacationPeriodPage({
    super.key,
    this.draft,
    this.selectedServices = const [],
  });

  final ServiceVacationDraft? draft;
  final List<String> selectedServices;

  @override
  State<ServiceVacationPeriodPage> createState() =>
      _ServiceVacationPeriodPageState();
}

class _ServiceVacationPeriodPageState extends State<ServiceVacationPeriodPage> {
  DateTime? _startDate;
  DateTime? _endDate;
  late DateTime _displayMonth;

  bool _selectingStart = true;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _displayMonth = DateTime(_today.year, _today.month);
  }

  // Maximum vacation period: four calendar months from the selected start date.
  DateTime? get _maxEndDate {
    final start = _startDate;
    if (start == null) return null;

    final target = DateTime(start.year, start.month + 4, 1);
    final lastDay = DateTime(target.year, target.month + 1, 0).day;

    return DateTime(
      target.year,
      target.month,
      start.day > lastDay ? lastDay : start.day,
    );
  }

  int get _selectedDays {
    if (_startDate == null || _endDate == null) return 0;
    return _endDate!.difference(_startDate!).inDays;
  }

  int get _maximumDays {
    final start = _startDate;
    final maxEnd = _maxEndDate;
    if (start == null || maxEnd == null) return 120;
    return maxEnd.difference(start).inDays;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _months[date.month - 1].substring(0, 3);
    return '$day $month ${date.year}';
  }

  bool _isSameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  bool _isDisabled(DateTime date, {required bool forStart}) {
    if (date.isBefore(_today)) {
      return true;
    }

    if (!forStart) {
      final start = _startDate;
      final maxEnd = _maxEndDate;
      if (start == null || maxEnd == null) return true;
      return !date.isAfter(start) || date.isAfter(maxEnd);
    }

    return false;
  }

  Future<void> _openCalendarPicker({required bool forStart}) async {
    if (!forStart && _startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a deactivation date first.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      setState(() => _selectingStart = true);
      return;
    }

    final targetDate = (forStart ? _startDate : _endDate) ?? _startDate ?? _today;
    setState(() {
      _selectingStart = forStart;
      _displayMonth = DateTime(targetDate.year, targetDate.month);
    });

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ServiceVacationColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          void changeSheetMonth(int amount) {
            setSheetState(() {
              _displayMonth = DateTime(
                _displayMonth.year,
                _displayMonth.month + amount,
              );
            });
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ServiceVacationColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          forStart
                              ? 'Select deactivation date'
                              : 'Select resume date',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ServiceVacationColors.headingBlue,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildCalendar(
                    forStart: forStart,
                    onChangeMonth: changeSheetMonth,
                    onPickDate: (date) {
                      _selectDate(date, forStart: forStart);
                      Navigator.of(sheetCtx).pop();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _selectDate(DateTime date, {required bool forStart}) {
    if (_isDisabled(date, forStart: forStart)) return;

    var clearedInvalidEnd = false;
    setState(() {
      if (forStart) {
        _startDate = date;
        final maxEnd = _maxEndDate!;

        if (_endDate != null &&
            (!_endDate!.isAfter(date) || _endDate!.isAfter(maxEnd))) {
          _endDate = null;
          clearedInvalidEnd = true;
        }

        _selectingStart = false;
      } else {
        _endDate = date;
      }
    });

    if (clearedInvalidEnd) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Previously selected resume date was cleared. Please choose a new resume date.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleContinue() {
    final start = _startDate;
    final end = _endDate;
    final maxEnd = _maxEndDate;

    if (start == null || end == null || maxEnd == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both deactivation and resume dates.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedDays <= 0 || end.isAfter(maxEnd) || start.isBefore(_today)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a valid vacation period (up to 4 months).',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (GoRouter.maybeOf(context) != null) {
      context.push(
        AppRoutes.serviceVacationBalance,
        extra: (
          draft: widget.draft,
          selectedServices: widget.selectedServices,
          deactivationDate: start,
          resumeDate: end,
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServiceVacationBalancePage(
            draft: widget.draft,
            selectedServices: widget.selectedServices,
            deactivationDate: start,
            resumeDate: end,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ServiceVacationColors.pageBg,
      body: Column(
        children: [
          ServiceVacationTopBar(
            title: 'Service Vacation',
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(
                  '/services/vacation/services',
                  extra: widget.draft,
                );
              }
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ServiceVacationStepper(currentStep: 3),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 3 / 6,
                      minHeight: 4,
                      backgroundColor: Color(0xFFD0D8E2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ServiceVacationColors.skyBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ServiceVacationSectionHeader(
                    title: 'Vacation period',
                    subtitle: 'Step 3 of 6',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Select the deactivation date and resume '
                    'date for your service vacation.',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 13.5,
                      color: ServiceVacationColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateCard(
                          title: 'Deactivation date',
                          date: _startDate,
                          selected: _selectingStart,
                          onTap: () => _openCalendarPicker(forStart: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDateCard(
                          title: 'Resume date',
                          date: _endDate,
                          selected: !_selectingStart,
                          onTap: () => _openCalendarPicker(forStart: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildPeriodSummary(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ServiceVacationBottomButton(
        label: 'Continue',
        onPressed: _handleContinue,
        showArrow: true,
      ),
    );
  }

  Widget _buildDateCard({
    required String title,
    required DateTime? date,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final hasDate = date != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: ServiceVacationColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? ServiceVacationColors.blue
                : ServiceVacationColors.outlineMuted,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 11.5,
                color: ServiceVacationColors.textSecondary,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              hasDate ? _formatDate(date) : 'Select date',
              style: AppTextStyles.titleSmall.copyWith(
                fontSize: 15,
                fontWeight: hasDate ? FontWeight.w700 : FontWeight.w500,
                color: hasDate
                    ? ServiceVacationColors.textPrimary
                    : ServiceVacationColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar({
    required bool forStart,
    required void Function(int) onChangeMonth,
    required void Function(DateTime) onPickDate,
  }) {
    final firstDay = DateTime(
      _displayMonth.year,
      _displayMonth.month,
      1,
    );

    final daysInMonth = DateTime(
      _displayMonth.year,
      _displayMonth.month + 1,
      0,
    ).day;

    final offset = firstDay.weekday - 1;
    final totalCells = ((offset + daysInMonth + 6) ~/ 7) * 7;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ServiceVacationColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ServiceVacationColors.outlineMuted,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => onChangeMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(
                '${_months[_displayMonth.month - 1]} ${_displayMonth.year}',
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              IconButton(
                onPressed: () => onChangeMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final day in ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: ServiceVacationColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 3,
              childAspectRatio: 1.12,
            ),
            itemBuilder: (context, index) {
              final day = index - offset + 1;

              if (day < 1 || day > daysInMonth) {
                return const SizedBox.shrink();
              }

              final date = DateTime(
                _displayMonth.year,
                _displayMonth.month,
                day,
              );

              return _buildCalendarDay(
                date,
                forStart: forStart,
                onPickDate: onPickDate,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarDay(
    DateTime date, {
    required bool forStart,
    required void Function(DateTime) onPickDate,
  }) {
    final start = _startDate;
    final end = _endDate;
    final isStart = start != null && _isSameDate(date, start);
    final isEnd = end != null && _isSameDate(date, end);
    final isSelected = isStart || isEnd;
    final isInRange =
        start != null && end != null && date.isAfter(start) && date.isBefore(end);
    final disabled = _isDisabled(date, forStart: forStart);

    Color background = Colors.transparent;
    Color textColor = ServiceVacationColors.textPrimary;

    if (isSelected) {
      background = ServiceVacationColors.blue;
      textColor = Colors.white;
    } else if (isInRange) {
      background = ServiceVacationColors.softBlue;
      textColor = ServiceVacationColors.blue;
    } else if (disabled) {
      textColor = ServiceVacationColors.textHint;
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: disabled ? null : () => onPickDate(date),
        child: Center(
          child: Text(
            '${date.day}',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 13,
              color: textColor,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              decoration: disabled && !isSelected
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSummary() {
    final maxDays = _maximumDays;
    final progress = (_startDate != null && _endDate != null && maxDays > 0)
        ? (_selectedDays / maxDays).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ServiceVacationColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ServiceVacationColors.outlineMuted,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$_selectedDays days selected',
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                'Max 4 months',
                style: AppTextStyles.bodySmall.copyWith(
                  color: ServiceVacationColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: ServiceVacationColors.divider,
              valueColor: const AlwaysStoppedAnimation<Color>(
                ServiceVacationColors.actionGreen,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Services resume automatically on the resume date.\n'
            'Service vacation can be used once a year.',
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 12.5,
              height: 1.5,
              color: ServiceVacationColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
