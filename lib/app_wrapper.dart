import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meal_planing/dashboard_screen.dart';
import 'package:meal_planing/notification_sync_gate.dart';
import 'package:meal_planing/onboarding_screen.dart';

class AppWrapper extends StatelessWidget {
  const AppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Loading වෙනකොට
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // User logged in නම් Dashboard
        if (snapshot.hasData && snapshot.data != null) {
          return const NotificationSyncGate(child: DashboardScreen());
        }

        // Logged out නම් Onboarding
        return const OnboardingScreen();
      },
    );
  }
}
