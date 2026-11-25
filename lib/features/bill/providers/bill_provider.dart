import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock/mock_data.dart';
import '../data/models/bill_model.dart';
final billProvider = FutureProvider<BillModel>((ref) async => MockData.currentBill);
