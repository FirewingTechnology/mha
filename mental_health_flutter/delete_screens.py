import os

patient_screens_to_delete = [
    'appointments_screen.dart',
    'appointment_booking_screen.dart',
    'availability_mode_screen.dart',
    'chat_with_doctor_screen.dart',
    'chat_with_psychiatrist_screen.dart',
    'counselors_screen.dart',
    'doctors_screen.dart',
    'doctor_availability_calendar_screen.dart',
    'doctor_profile_screen.dart',
    'doctor_rating_screen.dart',
    'doctor_specialties_screen.dart',
    'find_professional_screen.dart',
    'psychiatrist_availability_calendar_screen.dart',
    'psychiatrist_profile_screen.dart',
    'psychiatrist_rating_screen.dart',
    'status_management_screen.dart',
    'medical_records_screen.dart',
    'medications_screen.dart',
    'prescriptions_screen.dart'
]

provider_screens_to_delete = [
    'provider_schedule_screen.dart',
    # We will also consolidate buddy_home, counselor_home, psychiatrist_home into expert_dashboard
    'buddy_home.dart',
    'business_coach_home.dart',
    'counselor_home.dart',
    'psychiatrist_home.dart'
]

for f in patient_screens_to_delete:
    p = os.path.join('lib', 'screens', 'patient', f)
    if os.path.exists(p):
        os.remove(p)
        print(f"Deleted {p}")

for f in provider_screens_to_delete:
    p = os.path.join('lib', 'screens', 'provider', f)
    if os.path.exists(p):
        os.remove(p)
        print(f"Deleted {p}")

print("Deletion complete.")
