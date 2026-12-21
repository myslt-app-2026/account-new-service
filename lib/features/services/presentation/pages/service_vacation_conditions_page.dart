import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';

/// Intro and conditions screen shown before starting a Service Vacation request.
///
/// When this page opens, a verification popup appears over it. Step 1 asks
/// for the mobile number registered with SLT, step 2 asks for the 6-digit code
/// sent to that number. Only after the code is accepted can the user continue
/// with "Start Application".
class ServiceVacationConditionsPage extends StatefulWidget {
  const ServiceVacationConditionsPage({super.key, this.registeredMobile});

  /// SLT-registered mobile of the logged-in account. The number typed in the
  /// popup must match it. When null (mock), any valid number is accepted.
  /// TODO: pass the real number from the logged-in user.
  final String? registeredMobile;

  @override
  State<ServiceVacationConditionsPage> createState() =>
      _ServiceVacationConditionsPageState();
}

class _ServiceVacationConditionsPageState
    extends State<ServiceVacationConditionsPage> {
  static const _conditions = <String>[
    'Only the registered owner can apply. Verification is done with an OTP sent to the SLT-registered mobile number.',
    'Services can be paused for up to 4 months, once a year, and resume automatically on the selected date.',
    'Any outstanding bill must be settled before the vacation starts.',
    'Line rental is still charged for Megaline and SLT Fibre. Broadband and PEO TV rentals are waived.',
    'A one-time Rs. 500 admin fee + government taxes will be added to the next bill with the voice rental. This fee is not refunded once the vacation starts.',
  ];

  bool _verified = false;

  @override
  void initState() {
    super.initState();
    // Open the OTP popup as soon as the page is shown.
    WidgetsBinding.instance.addPostFrameCallback((_) => _showOtpSheet());
  }

  Future<void> _showOtpSheet({bool leaveOnCancel = true}) async {
    if (!mounted) return;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false, // tapping outside does not close it
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => PopScope(
        canPop: false,
        // Phone back button = Cancel.
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) Navigator.of(sheetContext).pop(false);
        },
        child: _LoginOtpSheet(registeredMobile: widget.registeredMobile),
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      setState(() => _verified = true);
    } else if (leaveOnCancel) {
      _navigateBack(context);
    }
  }

  void _navigateBack(BuildContext context) {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.services);
    }
  }

  void _start() {
    // Not verified yet (e.g. popup was cancelled and the page stayed): ask again.
    if (!_verified) {
      _showOtpSheet(leaveOnCancel: false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.push(AppRoutes.serviceVacationApply);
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
                          'Terms & Conditions',
                          style: AppTextStyles.headlineMedium.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: ServiceVacationColors.headingBlue,
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0; i < _conditions.length; i++) ...[
                          _ConditionRow(text: _conditions[i]),
                          if (i < _conditions.length - 1)
                            const SizedBox(height: 14),
                        ],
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
        onPressed: _start,
      ),
    );
  }
}

// ─── OTP popup (bottom sheet) ──────────────────────────────────────────────

/// Verification popup. Pops `true` when the code is accepted and `false` when
/// the user cancels.
///
/// Step 1: the user types the mobile number registered with SLT.
/// Step 2: the user types the 6-digit code sent to that number.
///
/// Rules:
/// - Each code gives 3 tries. A wrong code shows "2 attempts left", then
///   "1 attempt left". After the 3rd wrong try the boxes lock and the user
///   waits a 60 second countdown before "Resend code" unlocks.
/// - A code is sent when the popup opens (code 1 of 3).
/// - "Resend code" unlocks after a 30 second countdown, and gives code 2, then
///   code 3. Each new code starts a new 30 second countdown.
/// - After the 3rd code the user must wait a 60 second countdown before
///   "Resend code" unlocks again. Pressing it starts a fresh round of 3 codes.
class _LoginOtpSheet extends StatefulWidget {
  const _LoginOtpSheet({this.registeredMobile});

  /// The number SLT has on record. Null in mock mode.
  final String? registeredMobile;

  @override
  State<_LoginOtpSheet> createState() => _LoginOtpSheetState();
}

class _LoginOtpSheetState extends State<_LoginOtpSheet> {
  static const _maxCodes = 3; // codes that can be sent in one round
  static const _shortWait = 30; // seconds before the next code can be asked
  static const _longWait = 60; // seconds to wait after the 3rd code
  static const _maxAttempts = 3; // wrong codes allowed for each sent code

  final _mobile = TextEditingController();
  final _otp = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  bool _otpStep = false; // false = asking for the number, true = asking for the code
  String _enteredMobile = '';
  String? _mobileError;
  int _seconds = _shortWait;
  int _codesSent = 1; // the first code is sent when the popup opens
  int _attemptsLeft = _maxAttempts;
  bool _busy = false;
  String? _error;
  String? _notice;

  bool get _limitReached => _codesSent >= _maxCodes;
  bool get _locked => _attemptsLeft <= 0;

  String get _attemptsText =>
      '$_attemptsLeft ${_attemptsLeft == 1 ? 'attempt' : 'attempts'} left';

  @override
  void initState() {
    super.initState();
    _otp.addListener(() {
      if (_error != null || _notice != null) {
        setState(() {
          _error = null;
          _notice = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _mobile.dispose();
    _otp.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    _seconds = seconds;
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

  /// Shows only the last 2 digits, e.g. 07X XXX XX67.
  String get _maskedMobile => _enteredMobile.length >= 2
      ? '07X XXX XX${_enteredMobile.substring(_enteredMobile.length - 2)}'
      : '07X XXX XXXX';

  /// MOCK: matches the number given to the page. With no number given, any
  /// number is "registered" except 0700000000 (use it to test the error).
  /// TODO: check the number against SLT records with the SLT API.
  bool _isRegistered(String number) {
    final reg = widget.registeredMobile?.replaceAll(' ', '');
    if (reg != null && reg.isNotEmpty) return number == reg;
    return number != '0700000000';
  }

  Future<void> _sendCode() async {
    if (_busy) return;
    final number = _mobile.text.trim();
    if (!RegExp(r'^07\d{8}$').hasMatch(number)) {
      setState(() => _mobileError =
          'Enter a valid 10-digit mobile number, e.g. 0771234567');
      return;
    }
    setState(() => _busy = true);
    // TODO: ask the SLT API to send the first code to this number.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    if (!_isRegistered(number)) {
      setState(() {
        _busy = false;
        _mobileError =
            "This number isn't registered with SLT for this account.";
      });
      return;
    }
    _otp.clear();
    setState(() {
      _busy = false;
      _enteredMobile = number;
      _otpStep = true;
      _codesSent = 1;
      _attemptsLeft = _maxAttempts;
      _error = null;
      _notice = null;
    });
    _startTimer(_shortWait);
  }

  void _changeNumber() {
    _timer?.cancel();
    _otp.clear();
    setState(() {
      _otpStep = false;
      _error = null;
      _notice = null;
    });
  }

  String get _countdown =>
      '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';

  /// The line under the boxes: error, notice, or which code this is.
  String get _statusText {
    if (_locked) {
      return _seconds > 0
          ? 'Too many wrong attempts. Try again in $_countdown.'
          : 'Too many wrong attempts. Tap Resend code to get a new code.';
    }
    if (_error != null) return _error!;
    if (_notice != null) return _notice!;
    if (_limitReached) {
      return _seconds > 0
          ? 'All $_maxCodes codes used. You can ask for a new code in $_countdown.'
          : 'You can ask for a new code now.';
    }
    return 'Code $_codesSent of $_maxCodes  •  $_attemptsText';
  }

  Color get _statusColor {
    if (_locked || _error != null) return AppColors.error;
    if (_notice != null) return ServiceVacationColors.activeFg;
    return ServiceVacationColors.textSecondary;
  }

  /// MOCK: any 6-digit code is accepted, except 000000 (use it to test the
  /// wrong code message).
  /// TODO: verify the OTP with the SLT API.
  Future<bool> _checkCode(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return code.length == 6 && code != '000000';
  }

  Future<void> _submit() async {
    if (_busy || _locked) return;
    final code = _otp.text;
    if (code.length != 6) {
      setState(() => _error = 'Please enter the 6-digit code');
      _focus.requestFocus();
      return;
    }
    setState(() => _busy = true);
    final ok = await _checkCode(code);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }

    final left = _attemptsLeft - 1;
    _otp.clear(); // clear first, then set the message below
    setState(() {
      _busy = false;
      _attemptsLeft = left;
      _error = left > 0
          ? 'Invalid code. ${left == 1 ? '1 attempt' : '$left attempts'} left.'
          : null;
    });
    // Out of attempts: lock the boxes and start the 60 second wait.
    if (left <= 0) {
      _startTimer(_longWait);
      _focus.unfocus();
    }
  }

  void _resend() {
    if (_seconds > 0) return;
    // TODO: ask the SLT API to send a new code.
    _otp.clear();
    // After the 60 second wait a new round starts from code 1.
    final next = _limitReached ? 1 : _codesSent + 1;
    setState(() {
      _codesSent = next;
      _attemptsLeft = _maxAttempts;
      _error = null;
      _notice = 'A new code has been sent';
    });
    _startTimer(next >= _maxCodes ? _longWait : _shortWait);
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: ServiceVacationColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 16 + bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD0D8E2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              if (!_otpStep) ..._mobileStepChildren(),
              if (_otpStep) ...[
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: ServiceVacationColors.softBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.smartphone_outlined,
                  size: 36,
                  color: ServiceVacationColors.blue,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Enter the 6-digit code',
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: ServiceVacationColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sent to your SLT-registered mobile $_maskedMobile. Only the registered owner can apply for a Service Vacation.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 14,
                  height: 1.45,
                  color: ServiceVacationColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              _OtpBoxes(
                controller: _otp,
                focusNode: _focus,
                hasError: _error != null || _locked,
                enabled: !_busy && !_locked,
              ),
              // Always visible: which code this is, or the error / notice.
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _statusText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: (_error != null || _locked)
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: _statusColor,
                  ),
                ),
              ),
              const SizedBox(height: 10),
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
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: (_busy || _locked) ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ServiceVacationColors.blue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _busy
                        ? ServiceVacationColors.blue
                        : const Color(0xFFC9D0DD),
                    disabledForegroundColor:
                        _busy ? Colors.white : const Color(0xFF3E4A5E),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _busy ? 'Verifying...' : (_locked ? 'Locked' : 'Verify'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _busy ? null : _changeNumber,
                style: TextButton.styleFrom(
                  foregroundColor: ServiceVacationColors.blue,
                  minimumSize: const Size.fromHeight(40),
                ),
                child: const Text(
                  'Change number',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: _busy ? null : () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: ServiceVacationColors.textSecondary,
                  minimumSize: const Size.fromHeight(40),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Step 1: ask for the SLT-registered mobile number.
  List<Widget> _mobileStepChildren() {
    return [
      Container(
        width: 76,
        height: 76,
        decoration: const BoxDecoration(
          color: ServiceVacationColors.softBlue,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.phone_android_outlined,
          size: 36,
          color: ServiceVacationColors.blue,
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'Verify your mobile number',
        textAlign: TextAlign.center,
        style: AppTextStyles.titleMedium.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: ServiceVacationColors.textPrimary,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Enter the mobile number registered with SLT for this account. We will send a 6-digit code to it. Only the registered owner can apply for a Service Vacation.',
        textAlign: TextAlign.center,
        style: AppTextStyles.bodySmall.copyWith(
          fontSize: 14,
          height: 1.45,
          color: ServiceVacationColors.textSecondary,
        ),
      ),
      const SizedBox(height: 20),
      TextField(
        controller: _mobile,
        enabled: !_busy,
        autofocus: true,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.done,
        maxLength: 10,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) {
          if (_mobileError != null) setState(() => _mobileError = null);
        },
        onSubmitted: (_) => _sendCode(),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: ServiceVacationColors.textPrimary,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: '07X XXX XXXX',
          labelText: 'Mobile number',
          errorText: _mobileError,
          errorMaxLines: 2,
          prefixIcon: const Icon(Icons.call_outlined),
          filled: true,
          fillColor: ServiceVacationColors.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: ServiceVacationColors.outlineMuted,
              width: 1.3,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: ServiceVacationColors.outlineMuted,
              width: 1.3,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: ServiceVacationColors.blue,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.error, width: 1.6),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.error, width: 2),
          ),
        ),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: _busy ? null : _sendCode,
          style: ElevatedButton.styleFrom(
            backgroundColor: ServiceVacationColors.blue,
            foregroundColor: Colors.white,
            disabledBackgroundColor: ServiceVacationColors.blue,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            _busy ? 'Sending...' : 'Send code',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      const SizedBox(height: 4),
      TextButton(
        onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        style: TextButton.styleFrom(
          foregroundColor: ServiceVacationColors.textSecondary,
          minimumSize: const Size.fromHeight(40),
        ),
        child: const Text(
          'Cancel',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    ];
  }
}

/// Six boxes that show the typed digits. A transparent text field sits on top
/// of them and takes the keyboard input.
class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.enabled,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final bool enabled;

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
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: enabled
                              ? ServiceVacationColors.surface
                              : ServiceVacationColors.pageBg,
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
                onTap: enabled
                    ? () {
                        focusNode.requestFocus();
                        SystemChannels.textInput.invokeMethod('TextInput.show');
                      }
                    : null,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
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
                    disabledBorder: InputBorder.none,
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

// ─── Page widgets (unchanged) ──────────────────────────────────────────────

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

class _ConditionRow extends StatelessWidget {
  const _ConditionRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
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
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: ServiceVacationColors.textPrimary,
              height: 1.45,
            ),
          ),
        ),
      ],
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
