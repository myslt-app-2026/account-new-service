import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/request_widgets.dart';

const Color sltBlue = Color(0xFF0062C6);
const Color sltNavy = Color(0xFF0753AD);

class ReconnectionPage extends ConsumerStatefulWidget {
  const ReconnectionPage({super.key});

  @override
  ConsumerState<ReconnectionPage> createState() => _ReconnectionPageState();
}

class _ReconnectionPageState extends ConsumerState<ReconnectionPage> {
  int _currentStep = 1;

  // Step 1 state
  final selectedServices = <String>{'SLT Broadband Internet (ADSL/Wi-Max)'};

  final services = const [
    (
      'Voice (Telephone)',
      'Reactivate your landline service',
      Icons.call_outlined,
    ),
    (
      'PeoTV',
      'Reactivate your TV service',
      Icons.tv_outlined,
    ),
    (
      'SLT Broadband Internet (ADSL/Wi-Max)',
      'Reactivate your internet service',
      Icons.wifi_rounded,
    ),
  ];

  // Step 2 state
  String paymentMethod = 'online';
  bool acceptedAgreement = false;
  String signatureMethod = 'draw'; // 'draw' or 'upload'
  final List<Offset?> signaturePoints = [];
  Uint8List? uploadedSignatureBytes;
  String? uploadedFileName;

  // Step 3 state
  bool confirmedDeclaration = true;

  Future<void> _pickSignatureImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      setState(() {
        uploadedSignatureBytes = bytes;
        uploadedFileName = pickedFile.name;
        signaturePoints.clear();
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Signature uploaded: ${pickedFile.name}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick signature image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearSignature() {
    setState(() {
      signaturePoints.clear();
      uploadedSignatureBytes = null;
      uploadedFileName = null;
    });
  }

  void _handleBack() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    }
  }

  void _goToStep2() {
    if (selectedServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one service to reactivate.')),
      );
      return;
    }
    setState(() => _currentStep = 2);
  }

  void _goToStep3() {
    final hasSignature = signaturePoints.isNotEmpty || uploadedSignatureBytes != null;
    if (!acceptedAgreement || !hasSignature) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the agreement and provide your signature.'),
        ),
      );
      return;
    }
    setState(() => _currentStep = 3);
  }

  void _submitReconnection() {
    if (!confirmedDeclaration) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please confirm the declaration to proceed.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('Request Submitted', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your reconnection request has been successfully submitted.',
              style: TextStyle(fontSize: 14, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Services: ${selectedServices.join(', ')}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Payment: ${paymentMethod == 'online' ? 'Pay Online Now' : 'I have already paid'}',
                    style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Reference ID: REC-2026-90418',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: sltNavy),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: sltNavy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/');
            },
            child: const Text('Back to Services'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const pendingBalance = 2450.0;

    final VoidCallback onContinue;
    final String buttonLabel;
    if (_currentStep == 1) {
      onContinue = _goToStep2;
      buttonLabel = 'Next: Details & Documents';
    } else if (_currentStep == 2) {
      onContinue = _goToStep3;
      buttonLabel = 'Next Step';
    } else {
      onContinue = _submitReconnection;
      buttonLabel = 'Submit Request';
    }

    return RequestScaffold(
      title: 'Reconnection',
      step: _currentStep - 1,
      onBack: _handleBack,
      onContinue: onContinue,
      buttonLabel: buttonLabel,
      child: switch (_currentStep) {
        1 => _buildStep1Content(),
        2 => _buildStep2Content(pendingBalance),
        _ => _buildStep3Content(pendingBalance),
      },
    );
  }

  Widget _buildStep1Content() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCustomerVerifiedCard(),
        const SizedBox(height: 16),
        const Text(
          'Select Services to Reactivate',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),
        ...services.map((service) {
          final isSelected = selectedServices.contains(service.$1);
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                if (isSelected) {
                  selectedServices.remove(service.$1);
                } else {
                  selectedServices.add(service.$1);
                }
              });
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? sltNavy : const Color(0xFFE2E8F0),
                  width: isSelected ? 1.8 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FD),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(service.$3, color: sltNavy, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.$1,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          service.$2,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isSelected ? sltNavy : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected ? sltNavy : const Color(0xFF94A3B8),
                        width: 1.5,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStep2Content(double pendingBalance) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCustomerVerifiedCard(),
        const SizedBox(height: 16),

        // Pending Balance Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.credit_card_outlined, color: sltNavy, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Pending Balance Settlement',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => paymentMethod = 'online'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: paymentMethod == 'online' ? const Color(0xFFF0F7FF) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: paymentMethod == 'online' ? sltNavy : const Color(0xFFE2E8F0),
                      width: paymentMethod == 'online' ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.credit_card_rounded, color: sltNavy, size: 22),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Pay Online Now (Recommended)',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                      Icon(
                        paymentMethod == 'online' ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: paymentMethod == 'online' ? sltNavy : const Color(0xFF94A3B8),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => paymentMethod = 'paid'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: paymentMethod == 'paid' ? const Color(0xFFF0F7FF) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: paymentMethod == 'paid' ? sltNavy : const Color(0xFFE2E8F0),
                      width: paymentMethod == 'paid' ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: sltNavy, size: 22),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'I have already paid',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                      Icon(
                        paymentMethod == 'paid' ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: paymentMethod == 'paid' ? sltNavy : const Color(0xFF94A3B8),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Agreement Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.description_outlined, color: sltNavy, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Customer Agreement',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'I request reactivation of the selected services and agree to applicable reconnection charges.',
                style: TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(() => acceptedAgreement = !acceptedAgreement),
                child: Row(
                  children: [
                    Checkbox(
                      value: acceptedAgreement,
                      activeColor: sltNavy,
                      onChanged: (v) => setState(() => acceptedAgreement = v ?? false),
                    ),
                    const Expanded(
                      child: Text(
                        'I accept the Terms and Conditions',
                        style: TextStyle(fontSize: 13, color: Color(0xFF1E293B), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Signature Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Digital Signature *',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => signatureMethod = 'draw'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: signatureMethod == 'draw' ? const Color(0xFFF0F7FF) : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: signatureMethod == 'draw' ? sltNavy : const Color(0xFFCBD5E1),
                          ),
                        ),
                        child: const Center(
                          child: Text('Draw Signature', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => signatureMethod = 'upload'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: signatureMethod == 'upload' ? const Color(0xFFF0F7FF) : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: signatureMethod == 'upload' ? sltNavy : const Color(0xFFCBD5E1),
                          ),
                        ),
                        child: const Center(
                          child: Text('Upload Image', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: signatureMethod == 'draw'
                    ? Stack(
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanStart: (d) => setState(() => signaturePoints.add(d.localPosition)),
                            onPanUpdate: (d) => setState(() => signaturePoints.add(d.localPosition)),
                            onPanEnd: (_) => setState(() => signaturePoints.add(null)),
                            child: CustomPaint(
                              painter: SignaturePainter(signaturePoints),
                              size: Size.infinite,
                              child: Center(
                                child: signaturePoints.isEmpty
                                    ? const Text('Draw your signature here', style: TextStyle(color: Colors.blueGrey, fontSize: 13))
                                    : null,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 6,
                            right: 6,
                            child: TextButton(
                              onPressed: _clearSignature,
                              child: const Text('Clear', style: TextStyle(color: Colors.red, fontSize: 12)),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: uploadedSignatureBytes != null
                            ? Stack(
                                children: [
                                  Center(child: Image.memory(uploadedSignatureBytes!, fit: BoxFit.contain)),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: IconButton(
                                      icon: const Icon(Icons.close, color: Colors.red),
                                      onPressed: _clearSignature,
                                    ),
                                  ),
                                ],
                              )
                            : OutlinedButton.icon(
                                onPressed: _pickSignatureImage,
                                icon: const Icon(Icons.cloud_upload_outlined, color: sltNavy),
                                label: const Text('Choose Signature File', style: TextStyle(color: sltNavy)),
                              ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Content(double pendingBalance) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFE0F2FE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Color(0xFF0284C7), size: 38),
              ),
              const SizedBox(height: 12),
              const Text(
                'Ready to Submit',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              const Text(
                'Review details and confirm your reconnection request.',
                style: TextStyle(fontSize: 13, color: Colors.blueGrey),
              ),
            ],
          ),
        ),

        // Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Request Details',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 12),
              _buildRow('Services', selectedServices.join(', ')),
              const Divider(height: 18),
              _buildRow('Payment Method', paymentMethod == 'online' ? 'Pay Online Now' : 'Already Paid'),
              const Divider(height: 18),
              _buildRow('Pending Balance', 'Rs. ${pendingBalance.toStringAsFixed(2)}'),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Declaration Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: InkWell(
            onTap: () => setState(() => confirmedDeclaration = !confirmedDeclaration),
            child: Row(
              children: [
                Checkbox(
                  value: confirmedDeclaration,
                  activeColor: sltNavy,
                  onChanged: (v) => setState(() => confirmedDeclaration = v ?? false),
                ),
                const Expanded(
                  child: Text(
                    'I confirm that the provided information is correct and request to reactivate the selected service(s).',
                    style: TextStyle(fontSize: 13, color: Color(0xFF334155)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerVerifiedCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        border: Border.all(color: const Color(0xFFBBF7D0)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 18),
              SizedBox(width: 8),
              Text(
                'Customer Information Verified',
                style: TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Kasun Samantha Perera • No. 45, Galle Road, Colombo 03',
            style: TextStyle(fontSize: 12, color: Color(0xFF334155)),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.blueGrey)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
        ),
      ],
    );
  }
}

class SignaturePainter extends CustomPainter {
  final List<Offset?> points;
  SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = sltNavy
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SignaturePainter oldDelegate) => true;
}
