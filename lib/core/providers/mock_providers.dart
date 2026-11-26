import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../mock/mock_data.dart';
import '../models/bill_model.dart';
import '../models/account_summary_model.dart';
import '../models/user_model.dart';

final billProvider = FutureProvider<BillModel>((ref) async => MockData.currentBill);
final homeProvider = FutureProvider<AccountSummaryModel>((ref) async => MockData.accountSummary);
final profileProvider = FutureProvider<UserEntity>((ref) async => MockData.currentUser);
