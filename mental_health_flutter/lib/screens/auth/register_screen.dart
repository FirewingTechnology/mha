// register_screen.dart
// Replaced by PatientRegisterScreen as part of UX-02 redesign.
// Class kept for backwards-compat.

import 'package:flutter/material.dart';
import 'patient_register_screen.dart';

/// Deprecated — use [PatientRegisterScreen] directly.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PatientRegisterScreen();
  }
}
