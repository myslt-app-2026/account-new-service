import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';
import 'reconnection_step2_page.dart' show SignaturePainter;

/// Step 5 of 6 for Service Vacation: Review & declaration (UI page 6).
///
/// Everything this page shows is passed in, so it can be wired to the
/// earlier steps later. Missing values show the placeholders from the UI PDF.
class ServiceVacationReviewPage extends StatefulWidget {
  const ServiceVacationReviewPage({
    super.key,
    this.draft,
    this.services = const ['Broadband', 'PEO TV'],
    this.deactivationDate,
    this.resumeDate,
    this.outstanding,
    this.onContinue,
  });

  /// Details from step 1 (telephone, name, NIC...).
  final ServiceVacationDraft? draft;

  /// Services chosen in step 2.
  final List<String> services;

  /// Dates chosen in step 3.
  final DateTime? deactivationDate;
  final DateTime? resumeDate;

  /// Outstanding balance from step 4, e.g. "Rs. 1,250.00".
  final String? outstanding;

  /// Called when all boxes are ticked and the button is pressed (go to page 7).
  final VoidCallback? onContinue;

  @override
  State<ServiceVacationReviewPage> createState() =>
      _ServiceVacationReviewPageState();
}

class _ServiceVacationReviewPageState extends State<ServiceVacationReviewPage> {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const _declarations = [
    'I declare that I am the registered owner of this connection and that the information given is true and correct.',
    '', // rich text with links, see _declarationText
    'I understand the vacation cannot exceed 4 months and can be applied for only once a year.',
    'I will settle my outstanding balance, and I agree that a one-time Rs. 500 admin fee plus government taxes will be added to my next bill. This fee is not refunded once the vacation has started.',
    'I understand line rental is still charged for Megaline & SLT Fibre, and only Broadband and PEO TV rentals are waived.',
  ];

  final List<bool> _checked = List<bool>.filled(5, false);
  String _signatureMethod = 'draw';
  final List<Offset?> _signaturePoints = [];
  Uint8List? _uploadedSignatureBytes;

  bool get _allChecked => _checked.every((c) => c);
  bool get _hasSignature =>
      _signaturePoints.any((p) => p != null) || _uploadedSignatureBytes != null;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

  void _navigateBack() {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.services);
    }
  }

  Future<void> _pickSignatureImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (bytes.lengthInBytes > 5 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File size exceeds 5 MB limit.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _uploadedSignatureBytes = bytes;
        _signaturePoints.clear();
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not pick signature image.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _clearSignature() {
    setState(() {
      _signaturePoints.clear();
      _uploadedSignatureBytes = null;
    });
  }

  void _continue() {
    // The button is always blue; if a box is not ticked, tell the user.
    if (!_allChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please tick all the declarations to continue'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_hasSignature) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide the registered owner signature'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final cb = widget.onContinue;
    if (cb != null) {
      cb();
      return;
    }
    // Inside the app: open Payment and pass the step 1 details.
    if (GoRouter.maybeOf(context) != null) {
      context.push(AppRoutes.serviceVacationPayment, extra: widget.draft);
      return;
    }
    // Preview mode (no router): just show a message.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Next: Payment'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final telephone = draft?.telephone ?? '[Telephone No.]';
    final period = (widget.deactivationDate != null && widget.resumeDate != null)
        ? '${_fmt(widget.deactivationDate!)} – ${_fmt(widget.resumeDate!)}'
        : '[Start date] – [End date]';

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
                    title: 'Review & declaration',
                    subtitle: 'Step 5 of 6',
                  ),
                  const SizedBox(height: 16),
                  _card(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              'Summary',
                              style: AppTextStyles.titleMedium.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ServiceVacationColors.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: _navigateBack,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(48, 36),
                                foregroundColor: ServiceVacationColors.blue,
                              ),
                              child: const Text(
                                'Edit',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                        _row('Telephone', telephone),
                        _row('Services', widget.services.join(', ')),
                        _row('Period', period),
                        _row('Pay now', widget.outstanding ?? 'Rs. [Outstanding]'),
                        _row('On next bill', 'Rs. 500 + govt. taxes'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Please confirm',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ServiceVacationColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _card(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (var i = 0; i < _declarations.length; i++) ...[
                          _declarationRow(i),
                          if (i < _declarations.length - 1)
                            const Divider(
                              height: 1,
                              color: ServiceVacationColors.divider,
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Signed by registered owner',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ServiceVacationColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _signatureMethodTab(
                                label: 'Draw Signature',
                                icon: Icons.edit_outlined,
                                selected: _signatureMethod == 'draw',
                                onTap: () =>
                                    setState(() => _signatureMethod = 'draw'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _signatureMethodTab(
                                label: 'Upload Signature',
                                icon: Icons.upload_file_outlined,
                                selected: _signatureMethod == 'upload',
                                onTap: () =>
                                    setState(() => _signatureMethod = 'upload'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 180,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: ServiceVacationColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: ServiceVacationColors.outlineTile,
                              width: 1.3,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: _signatureMethod == 'draw'
                                ? Stack(
                                    children: [
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onPanStart: (details) => setState(() {
                                          _signaturePoints
                                              .add(details.localPosition);
                                        }),
                                        onPanUpdate: (details) => setState(() {
                                          _signaturePoints
                                              .add(details.localPosition);
                                        }),
                                        onPanEnd: (_) => setState(() {
                                          _signaturePoints.add(null);
                                        }),
                                        child: CustomPaint(
                                          painter:
                                              SignaturePainter(_signaturePoints),
                                          size: Size.infinite,
                                          child: Center(
                                            child: _signaturePoints.isEmpty
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.center,
                                                    children: [
                                                      Icon(
                                                        Icons.edit_note_rounded,
                                                        color:
                                                            ServiceVacationColors
                                                                .textSecondary,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        'Draw your signature here',
                                                        style: AppTextStyles
                                                            .bodySmall
                                                            .copyWith(
                                                          fontSize: 13,
                                                          color:
                                                              ServiceVacationColors
                                                                  .textSecondary,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : null,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 8,
                                        right: 8,
                                        child: OutlinedButton.icon(
                                          onPressed: _clearSignature,
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                ServiceVacationColors.blue,
                                            side: const BorderSide(
                                              color: ServiceVacationColors
                                                  .outlineMuted,
                                            ),
                                            visualDensity:
                                                VisualDensity.compact,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 16,
                                          ),
                                          label: const Text(
                                            'Clear',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Center(
                                    child: _uploadedSignatureBytes != null
                                        ? Stack(
                                            children: [
                                              Center(
                                                child: Image.memory(
                                                  _uploadedSignatureBytes!,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                              Positioned(
                                                top: 6,
                                                right: 6,
                                                child: TextButton.icon(
                                                  onPressed: _clearSignature,
                                                  icon: const Icon(
                                                    Icons.close_rounded,
                                                    size: 16,
                                                  ),
                                                  label: const Text('Remove'),
                                                  style: TextButton.styleFrom(
                                                    foregroundColor:
                                                        AppColors.error,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.cloud_upload_outlined,
                                                color:
                                                    ServiceVacationColors.blue,
                                                size: 36,
                                              ),
                                              const SizedBox(height: 8),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      ServiceVacationColors
                                                          .blue,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 18,
                                                    vertical: 8,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                ),
                                                onPressed: _pickSignatureImage,
                                                child:
                                                    const Text('Choose File'),
                                              ),
                                            ],
                                          ),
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
        label: 'Continue to payment',
        onPressed: _continue,
      ),
    );
  }

  Widget _signatureMethodTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? ServiceVacationColors.softBlue
              : ServiceVacationColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? ServiceVacationColors.blue
                : ServiceVacationColors.outlineMuted,
            width: selected ? 1.6 : 1.1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? ServiceVacationColors.blue
                  : ServiceVacationColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? ServiceVacationColors.blue
                      : ServiceVacationColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ServiceVacationColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ServiceVacationColors.outlineTile, width: 1.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 14,
              color: ServiceVacationColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: ServiceVacationColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _declarationRow(int i) {
    final selected = _checked[i];
    return InkWell(
      onTap: () => setState(() => _checked[i] = !selected),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                      : ServiceVacationColors.outlineTile,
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
            const SizedBox(width: 12),
            Expanded(child: _declarationText(i)),
          ],
        ),
      ),
    );
  }

  Widget _declarationText(int i) {
    final base = AppTextStyles.bodySmall.copyWith(
      fontSize: 14,
      height: 1.45,
      color: ServiceVacationColors.textPrimary,
    );
    if (i != 1) return Text(_declarations[i], style: base);

    // TODO: open the Terms & Conditions / Agreement pages when tapped.
    final link = base.copyWith(
      color: ServiceVacationColors.blue,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          const TextSpan(text: 'I have read and agree to the '),
          TextSpan(text: 'Service Vacation Terms & Conditions', style: link),
          const TextSpan(text: ', which supplement the '),
          TextSpan(
            text: 'Agreement for the Provision of Telecommunication Service',
            style: link,
          ),
          const TextSpan(text: ', and any terms SLT may enforce in future.'),
        ],
      ),
    );
  }
}

/// Bottom button bar that is always blue, like the UI design.
class _BlueBottomBar extends StatelessWidget {
  const _BlueBottomBar({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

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
                foregroundColor: Colors.white,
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
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}