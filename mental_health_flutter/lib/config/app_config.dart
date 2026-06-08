class AppConfig {
  // Backend API URL - Using actual backend server IP
  // Backend is running on: http://72.62.194.27:8000/
  // API endpoints are at: http://72.62.194.27:8000/api
  static const String baseUrl = 'https://mental-health-backend-5mt2.onrender.com';
  static const String apiUrl = '$baseUrl/api';
  static const String socketUrl = baseUrl;
  
  // ZegoCloud Configuration (from web app)
  static const int zegoAppId = 425094433;
  static const String zegoAppToken = '04AAAAAGi26UgADIUlgY6Ag9SCGFSZcQCvBLp5YgrM8eViaPjjuQhzyEmFsI/FGlw3mIkerphUBUYZ7bEKrS+q2g2eMwk+NgifwEVdW0tQCeThS/6bJ5HxWjFn7xHIzitcClP12arfdXFZ4FJdhh0JPwPhuMi2mrynrJ8jddnKkqImvwKc/TNIbSWAsGeaBIka2/UsSlqbWSsALAbWfqffz9WVxPlFFBF/HjlLw/8vzeZaXpqR3rxjR4Vt6JSCXNx8D9EZk7GuswE=';
  static const String zegoServerSecret = '408de42146f3efbc35ac1615a04eed07';
  
  // Google OAuth Configuration
  static const String googleOAuthId = '882883097683-ohbds3no8ln9qtqvn2j003l9p14q4698.apps.googleusercontent.com';
  
  // API Endpoints
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String googleAuthEndpoint = '/google';
  static const String refreshTokenEndpoint = '/refresh-token';
  
  // User Endpoints
  static const String getUserEndpoint = '/user/profile';
  static const String updateUserEndpoint = '/user/update';
  
  // Psychiatrist Endpoints (renamed from Doctor endpoints)
  static const String getPsychiatristsEndpoint = '/psychiatrists';
  static const String getPsychiatristByIdEndpoint = '/psychiatrists';
  static const String updatePsychiatristEndpoint = '/psychiatrists/update';
  
  // Legacy: For backward compatibility with existing backend
  static const String getLegacyDoctorsEndpoint = '/doctors';
  static const String getDoctorsEndpoint = '/doctors'; // Kept for compatibility
  static const String getLegacyDoctorByIdEndpoint = '/doctors';
  static const String updateLegacyDoctorEndpoint = '/doctors/update';
  
  // Counselor Endpoints
  static const String getCounselorsEndpoint = '/counselors';
  static const String getCounselorByIdEndpoint = '/counselors';
  static const String updateCounselorEndpoint = '/counselors/update';
  
  // Patient Endpoints
  static const String getPatientsEndpoint = '/patients';
  static const String getPatientByIdEndpoint = '/patients';
  static const String updatePatientEndpoint = '/patients/update';
  
  // Appointment Endpoints
  static const String getAppointmentsEndpoint = '/listappointments';
  static const String createAppointmentEndpoint = '/appointments';
  static const String updateAppointmentEndpoint = '/appointments';
  static const String cancelAppointmentEndpoint = '/appointments';
  
  // Chat Endpoints
  static const String getChatRoomsEndpoint = '/chat/rooms';
  static const String getChatMessagesEndpoint = '/chat/messages';
  static const String sendMessageEndpoint = '/chat/send';
  
  // Call Endpoints
  static const String initiateCallEndpoint = '/call/initiate';
  static const String endCallEndpoint = '/call/end';
  static const String getCallHistoryEndpoint = '/call/history';
  
  // Payment Endpoints
  static const String createPaymentEndpoint = '/payments/create-order';
  static const String verifyPaymentEndpoint = '/payments/verify-callback';
  static const String getPaymentHistoryEndpoint = '/payments/';
  
  // Wallet Endpoints
  static const String getWalletEndpoint = '/wallet/balance';
  static const String addMoneyEndpoint = '/wallet/recharge_wallet';
  static const String withdrawMoneyEndpoint = '/wallet/withdraw';
  
  // Prescription Endpoints
  static const String getPrescriptionsEndpoint = '/prescriptions';
  static const String createPrescriptionEndpoint = '/prescriptions/create';
  
  // Review Endpoints
  static const String getReviewsEndpoint = '/reviews';
  static const String createReviewEndpoint = '/reviews/create';
  
  // Department Endpoints
  static const String getDepartmentsEndpoint = '/departments';
  
  // Availability Endpoints
  static const String getDoctorAvailabilityEndpoint = '/doctor-availability';
  static const String getCounselorAvailabilityEndpoint = '/counselor-availability';
  static const String updateAvailabilityEndpoint = '/availability/update';
  
  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String userRoleKey = 'user_role';
  static const String isLoggedInKey = 'is_logged_in';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int defaultPage = 1;
  
  // Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  
  // User Roles
  static const String rolePatient = 'patient';
  static const String roleDoctor = 'doctor';
  static const String roleCounselor = 'counselor';
  static const String roleAdmin = 'admin';
  static const String roleMindHealer = 'mind_healer';
}
