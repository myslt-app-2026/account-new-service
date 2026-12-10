import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';

/// Step 5 of 6 for Service Vacation: Sign digitally with an OTP (UI page 7).
class ServiceVacationSignPage extends StatefulWidget {
  const ServiceVacationSignPage({super.key, this.draft, this.onSigned});

  /// Details from step 1. The mobile number is only used to show "XX89".
  final ServiceVacationDraft? draft;

  /// Called after the code is accepted (go to the Payment page).
  final VoidCallback? onSigned;

  @override
  State<ServiceVacationSignPage> createState() =>
      _ServiceVacationSignPageState();
}

class _ServiceVacationSignPageState extends State<ServiceVacationSignPage> {
  static const _resendSeconds = 60;

  final _otp = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = _resendSeconds;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _otp.addListener(() => setState(() => _error = null));
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_seconds > 0) _seconds--;
        if (_seconds == 0) t.cancel();
      });
    });
  }

  String get _countdown =>
      '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';

  String get _maskedMobile {
    final m = (widget.draft?.mobile ?? '').replaceAll(' ', '');
    return m.length >= 2
        ? '07X XXX XX${m.substring(m.length - 2)}'
        : '07X XXX XXXX';
  }

  void _navigateBack() {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.services);
    }
  }

  /// MOCK: any 6-digit code is accepted.
  /// TODO: verify the OTP with the SLT API.
  Future<bool> _verify(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return code.length == 6;
  }

  Future<void> _sign() async {
    if (_busy) return;
    final code = _otp.text;
    // The button is always blue; if the code is not complete, tell the user.
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the 6-digit code'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _focus.requestFocus();
      return;
    }
    setState(() => _busy = true);
    final ok = await _verify(code);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) _error = 'Invalid code. Please try again.';
    });
    if (!ok) return;

    final cb = widget.onSigned;
    if (cb != null) {
      cb();
      return;
    }
    // Inside the app: open page 8 (Payment) and pass the step 1 details.
    if (GoRouter.maybeOf(context) != null) {
      context.push(AppRoutes.serviceVacationPayment, extra: widget.draft);
      return;
    }
    // Preview mode (no router): just show a message.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signed. Next: Payment (page 8)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _resend() {
    // TODO: ask the SLT API to send a new code.
    _otp.clear();
    _startTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('A new code has been sent'),
        behavior: SnackBarBehavior.floating,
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
            onBack: _navigateBack,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ServiceVacationStepper(currentStep: 5),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 5 / 6,
                      minHeight: 4,
                      backgroundColor: Color(0xFFD0D8E2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ServiceVacationColors.skyBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ServiceVacationSectionHeader(
                    title: 'Sign digitally',
                    subtitle: 'Step 5 of 6',
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: ServiceVacationColors.softBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.smartphone_outlined,
                        size: 42,
                        color: ServiceVacationColors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text(
                      'Enter the 6-digit code',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: ServiceVacationColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Sent to your SLT-registered mobile $_maskedMobile. Entering this code signs your Service Vacation agreement.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 14,
                      height: 1.45,
                      color: ServiceVacationColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _OtpBoxes(
                    controller: _otp,
                    focusNode: _focus,
                    hasError: _error != null,
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Didn't get it? ",
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 14,
                          color: ServiceVacationColors.textSecondary,
                        ),
                      ),
                      if (_seconds > 0)
                        Text(
                          'Resend in $_countdown',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: ServiceVacationColors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        )
                      else
                        TextButton(
                          onPressed: _resend,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(48, 36),
                            foregroundColor: ServiceVacationColors.blue,
                          ),
                          child: const Text(
                            'Resend code',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ServiceVacationColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: ServiceVacationColors.outlineTile,
                        width: 1.3,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: ServiceVacationColors.activeFg,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your signature, time and device are recorded with the application as your agreement.',
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 13.5,
                              height: 1.4,
                              color: ServiceVacationColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BlueBottomBar(
        label: _busy ? 'Verifying...' : 'Verify & sign',
        onPressed: _busy ? null : _sign,
        showArrow: false,
      ),
    );
  }
}

/// Six boxes that show the typed digits. A transparent text field sits on top
/// of them and takes the keyboard input.
class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({
    required this.controller,
    required this.focusNode,
    required this.hasError,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final text = value.text;
        return Stack(
          children: [
            Row(
              children: [
                for (var i = 0; i < 6; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Container(
                        height: 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ServiceVacationColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: hasError
                                ? AppColors.error
                                : (i < text.length
                                    ? ServiceVacationColors.blue
                                    : ServiceVacationColors.outlineMuted),
                            width: i < text.length ? 2 : 1.3,
                          ),
                        ),
                        child: Text(
                          i < text.length ? text[i] : '',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: ServiceVacationColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  focusNode.requestFocus();
                  SystemChannels.textInput.invokeMethod('TextInput.show');
                },
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  autocorrect: false,
                  enableSuggestions: false,
                  enableInteractiveSelection: false,
                  showCursor: false,
                  cursorColor: Colors.transparent,
                  style: const TextStyle(color: Colors.transparent),
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    fillColor: Colors.transparent,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Bottom button bar that is always blue, like the UI design.
class _BlueBottomBar extends StatelessWidget {
  const _BlueBottomBar({
    required this.label,
    required this.onPressed,
    this.showArrow = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ServiceVacationColors.surface,
        border: Border(top: BorderSide(color: ServiceVacationColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: ServiceVacationColors.blue,
                disabledBackgroundColor: ServiceVacationColors.blue,
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (showArrow) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}