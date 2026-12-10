import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';

/// Error screen E1 for Service Vacation: Mobile number not matched (UI page 10).
///
/// Shown when the mobile number typed in step 1 does not match SLT records.
class ServiceVacationMobileMismatchPage extends StatelessWidget {
  const ServiceVacationMobileMismatchPage({
    super.key,
    this.draft,
    this.attemptsLeft = 2,
    this.onTryAgain,
    this.onContactOffice,
  });

  /// Details from step 1 (only the telephone number is used).
  final ServiceVacationDraft? draft;

  /// How many tries are left, e.g. "2 attempts left".
  final int attemptsLeft;

  /// Called when "Try again" is pressed. Default: go back to step 1.
  final VoidCallback? onTryAgain;

  /// Called when "Contact Regional Office" is pressed.
  final VoidCallback? onContactOffice;

  static const _red = Color(0xFFB3261E);
  static const _redBg = Color(0xFFFDE9E7);

  void _navigateBack(BuildContext context) {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.services);
    }
  }

  void _tryAgain(BuildContext context) {
    final cb = onTryAgain;
    if (cb != null) {
      cb();
      return;
    }
    // Step 1 is the page before this one, so going back lets the user retype.
    _navigateBack(context);
  }

  void _contactOffice(BuildContext context) {
    final cb = onContactOffice;
    if (cb != null) {
      cb();
      return;
    }
    // TODO: open the Regional Office contact page / dialer.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Regional Office contact details will be available soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final telephone = draft?.telephone ?? '[Telephone No.]';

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
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      color: _redBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.phonelink_erase_outlined,
                      size: 42,
                      color: _red,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      "This number isn't registered with SLT",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 26,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: ServiceVacationColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      "The mobile number you entered doesn't match the one in SLT records for $telephone. Only the registered owner can apply online.",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 14.5,
                        height: 1.45,
                        color: ServiceVacationColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: ServiceVacationColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: ServiceVacationColors.outlineTile,
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What you can do',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ServiceVacationColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _tip(
                          1,
                          'Check the number and try again with your SLT-registered mobile',
                        ),
                        const SizedBox(height: 14),
                        _tip(
                          2,
                          'Changed your mobile? Update it at your SLT Regional Office first',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    attemptsLeft == 1
                        ? '1 attempt left'
                        : '$attemptsLeft attempts left',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 14,
                      color: ServiceVacationColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: ServiceVacationColors.surface,
          border: Border(top: BorderSide(color: ServiceVacationColors.divider)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    // If no attempts are left, "Try again" is blocked.
                    onPressed:
                        attemptsLeft > 0 ? () => _tryAgain(context) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ServiceVacationColors.blue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFC9D0DD),
                      disabledForegroundColor: const Color(0xFF3E4A5E),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Try again',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => _contactOffice(context),
                  style: TextButton.styleFrom(
                    foregroundColor: ServiceVacationColors.blue,
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: const Text(
                    'Contact Regional Office',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tip(int n, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: ServiceVacationColors.softBlue,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$n',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: ServiceVacationColors.blue,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 14.5,
                height: 1.45,
                color: ServiceVacationColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}