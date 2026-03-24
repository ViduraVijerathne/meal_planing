import 'dart:async';

import 'package:flutter/widgets.dart';

import 'notification_service.dart';
import 'user_profile_service.dart';

class NotificationSyncGate extends StatefulWidget {
  const NotificationSyncGate({super.key, required this.child});

  final Widget child;

  @override
  State<NotificationSyncGate> createState() => _NotificationSyncGateState();
}

class _NotificationSyncGateState extends State<NotificationSyncGate> {
  final UserProfileService _userProfileService = UserProfileService();
  StreamSubscription<dynamic>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = _userProfileService.watchCurrentUserProfile().listen((
      profile,
    ) {
      if (profile != null) {
        NotificationService.instance.syncForProfile(profile);
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    NotificationService.instance.cancelManagedNotifications();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
