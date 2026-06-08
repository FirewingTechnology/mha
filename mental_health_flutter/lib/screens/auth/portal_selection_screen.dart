// portal_selection_screen.dart
// This screen has been replaced by WelcomeScreen as part of the UX-02 redesign.
// The class is kept as a thin redirect so that any existing imports continue to
// compile without modification.

import 'package:flutter/material.dart';
import 'welcome_screen.dart';

/// Deprecated — use [WelcomeScreen] directly.
/// Kept for backwards-compat with existing navigation code.
class PortalSelectionScreen extends StatelessWidget {
  const PortalSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WelcomeScreen();
  }
}
