// login_screen.dart
// Replaced by UniversalLoginScreen as part of UX-02 redesign.
// Class kept for backwards-compat — any push to LoginScreen will show the
// new universal login experience.

import 'package:flutter/material.dart';
import 'universal_login_screen.dart';

/// Deprecated — use [UniversalLoginScreen] directly.
class LoginScreen extends StatelessWidget {
  /// portalType is ignored — role is now determined by the backend.
  final String portalType;

  const LoginScreen({super.key, this.portalType = 'user'});

  @override
  Widget build(BuildContext context) {
    return const UniversalLoginScreen();
  }
}
