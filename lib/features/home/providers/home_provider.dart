import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock/mock_data.dart';
import '../data/models/account_summary_model.dart';
final homeProvider = FutureProvider<AccountSummaryModel>((ref) async => MockData.accountSummary);
