// lib/core/services/current_owner_provider.dart
// Current owner ID provider for Riverpod

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:day_life/core/auth/auth_session_controller.dart';

final currentOwnerIdProvider = Provider<String>((ref) {
  final auth = ref.watch(authSessionControllerProvider);
  return auth.currentOwnerId;
});

final authSessionControllerProvider =
    ChangeNotifierProvider<AuthSessionController>((ref) {
      throw UnimplementedError('Override in main.dart with ProviderScope');
    });
