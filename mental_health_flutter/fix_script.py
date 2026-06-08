import os

def fix_doctor_profile():
    path = r'c:\Users\Lenovo\Downloads\mha\mha\mental_health_flutter\lib\screens\patient\doctor_profile_screen.dart'
    with open(path, 'r', encoding='utf-8') as f:
        text = f.read()

    import_str = "import 'package:provider/provider.dart';\nimport '../../providers/auth_provider.dart';\n"
    if "package:provider" not in text:
        text = text.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\n" + import_str)

    target = '''      final appointment = Appointment(
        id: '',
        patientId: '',
        doctorId: widget.doctor.id,
        scheduledAt: selectedDate,
        type: 'video_call',
        status: 'scheduled',
        notes: '',
      );

      // TODO: Implement booking endpoint
      await _appointmentService.createAppointment(appointment);'''

    replacement = '''      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.currentUser?.id ?? '';

      if (currentUserId.isEmpty) {
        throw Exception('User not logged in');
      }

      await _appointmentService.createAppointment(
        patientId: currentUserId,
        doctorId: widget.doctor.id,
        scheduledAt: selectedDate,
        reason: 'Consultation',
      );'''

    text = text.replace(target, replacement)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)

def fix_psychiatrist_profile():
    path = r'c:\Users\Lenovo\Downloads\mha\mha\mental_health_flutter\lib\screens\patient\psychiatrist_profile_screen.dart'
    with open(path, 'r', encoding='utf-8') as f:
        text = f.read()

    import_str = "import 'package:provider/provider.dart';\nimport '../../providers/auth_provider.dart';\n"
    if "package:provider" not in text:
        text = text.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\n" + import_str)

    target2 = '''      final appointment = Appointment(
        id: '',
        patientId: '',
        psychiatristId: widget.psychiatrist.id,
        scheduledAt: selectedDate,
        type: 'video_call',
        status: 'scheduled',
        notes: '',
      );

      // TODO: Implement booking endpoint
      await _appointmentService.createAppointment(appointment);'''

    replacement2 = '''      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.currentUser?.id ?? '';

      if (currentUserId.isEmpty) {
        throw Exception('User not logged in');
      }

      await _appointmentService.createAppointment(
        patientId: currentUserId,
        doctorId: widget.psychiatrist.id,
        scheduledAt: selectedDate,
        reason: 'Psychiatrist Consultation',
      );'''

    text = text.replace(target2, replacement2)
    text = text.replace("value: widget.psychiatrist.availability ?? 'Available',", "value: (widget.psychiatrist.availability ?? 'Available').toString(),")

    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)

def fix_status_management():
    path = r'c:\Users\Lenovo\Downloads\mha\mha\mental_health_flutter\lib\screens\patient\status_management_screen.dart'
    with open(path, 'r', encoding='utf-8') as f:
        text = f.read()

    text = text.replace("_getTypeIcon(appointment.type),", "_getTypeIcon(appointment.type ?? ''),")
    text = text.replace("_getTypeLabel(appointment.type),", "_getTypeLabel(appointment.type ?? ''),")

    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)

fix_doctor_profile()
fix_psychiatrist_profile()
fix_status_management()
