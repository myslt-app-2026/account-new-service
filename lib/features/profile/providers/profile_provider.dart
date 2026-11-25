import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock/mock_data.dart';
import '../../auth/domain/entities/user_entity.dart';
final profileProvider = FutureProvider<UserEntity>((ref) async => MockData.currentUser);
