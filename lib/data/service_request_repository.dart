import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service request repository handles OTP generation, validation and submission.
class ServiceRequestRepository {
  Future<void> sendOtp() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  Future<bool> verifyOtp(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return RegExp(r'^\d{6}$').hasMatch(code);
  }

  Future<String> submit({
    required String requestType,
    required String serviceId,
    required Map<String, String> details,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final n = (DateTime.now().millisecondsSinceEpoch % 900000) + 100000;
    return 'SR-${DateTime.now().year}-$n';
  }
}

final serviceRequestRepositoryProvider =
    Provider<ServiceRequestRepository>((ref) => ServiceRequestRepository());
