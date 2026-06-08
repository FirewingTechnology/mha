/// Configuration for terminology used throughout the app
/// This file maintains consistent naming conventions as per requirements
library;

class NamingConfig {
  // Role Names
  static const String roleDoctor = 'Psychiatrist'; // was Doctor
  static const String roleCounselor = 'Psychologist'; // was Counselor
  static const String roleMentor = 'Mentor';
  static const String roleBuddies = 'Buddies';
  
  // Mentor Categories
  static const String businessCoach = 'Business Coach';
  static const String liveCoach = 'Live Coach';
  
  // Medication/Store
  static const String medications = 'Store'; // was Medications
  static const String prescriptions = 'Prescription'; // now shows as PDF
  
  // Sections
  static const String myProgress = 'My Progress';
  static const String assessmentTest = 'Assessment Test';
  static const String bookSession = 'Book Session';
  static const String myActivity = 'My Activity';
  static const String blog = 'Blog';
  static const String liveHelp = 'Live Help';
  static const String mySessions = 'My Sessions';
  static const String testimonials = 'Testimonials';
  static const String todaysTask = 'Today\'s Task';
  static const String wallet = 'Wallet';
  
  // Doctor Panel Specialties
  static const String breakupDivorce = 'Breakup & Divorce Support';
  static const String workStress = 'Work Stress';
  static const String familyProblem = 'Family Problem';
  static const String wentOut = 'Went Out';
  
  // Appointment Types (now Support)
  static const String support = 'Support';
  static const String requestCall = 'Request to Call';
  static const String chat = 'Chat';
  static const String email = 'Email';
  
  // Session Types
  static const String videoCall = 'VC';
  static const String audioCall = 'Audio Call';
  static const String textChat = 'Chat';
  
  // Availability Status
  static const String live = 'Live';
  static const String emergency = 'Emergency';
  static const String completelyOffline = 'Completely Offline';
  
  // Medical Terms
  static const String diagnosis = 'Diagnosis'; // was CBT
  static const String previousDiagnosis = 'Previous Diagnosis';
  static const String dailyActivityReport = 'Daily Activity Progress Report';
  static const String medicalHistory = 'Medical History';
  static const String psychologicalHistory = 'Psychological History';
  
  // Doctor Profile Fields (Admin Only)
  static const String doctorProfileVisibility = 'Only admin panel shows full details. Users see only name.';
}
