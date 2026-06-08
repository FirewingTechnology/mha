// provider_login_screen.dart
// Replaced by UniversalLoginScreen as part of UX-02 redesign.
// Class kept for backwards-compat with any existing navigation code.

import 'package:flutter/material.dart';
import 'universal_login_screen.dart';

/// Deprecated — use [UniversalLoginScreen] directly.
class ProviderLoginScreen extends StatelessWidget {
  const ProviderLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const UniversalLoginScreen();
  }
}
