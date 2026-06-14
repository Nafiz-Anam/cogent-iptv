import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>(
  (_) => ConnectivityService.instance,
);

final connectivityStatusProvider = StreamProvider<ConnectivityStatus>((ref) {
  return ref.watch(connectivityServiceProvider).onStatusChange;
});

final isOnlineProvider = Provider<bool>((ref) {
  return ref
      .watch(connectivityStatusProvider)
      .maybeWhen(data: (s) => s == ConnectivityStatus.online, orElse: () => true);
});
