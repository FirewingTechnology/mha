import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';
import 'package:mental_health_flutter/models/user_model.dart';
class AppConfig {
  // Backend API URL
  static const String baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://mental-health-backend-5mt2.onrender.com');
  static const String apiUrl = '$baseUrl/api';
  static const String socketUrl = baseUrl;
  
  // ZegoCloud Configuration (from web app)
  static const int zegoAppId = 425094433;
  
  // Google OAuth Configuration
  static const String googleOAuthId = String.fromEnvironment('GOOGLE_OAUTH_ID', defaultValue: '');
  
  // API Endpoints
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String googleAuthEndpoint = '/google';
  static const String refreshTokenEndpoint = '/refresh-token';
  
  // User Endpoints
  static const String getUserEndpoint = '/user/profile';
  static const String updateUserEndpoint = '/user/update';
  
  // Psychiatrist Endpoints (renamed from Doctor endpoints)
  static const String getPsychiatristsEndpoint = '/doctors';
  static const String getPsychiatristByIdEndpoint = '/doctors';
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
  
  // NIVARA V2 Discovery Endpoint
  static const String discoverProfessionalsEndpoint = '/professionals/discover';
  
  // Patient Endpoints
  static const String getPatientsEndpoint = '/patients';
  static const String getPatientByIdEndpoint = '/patients';
  static const String updatePatientEndpoint = '/patients/update';
  
  // Appointment Endpoints
  static const String getAppointmentsEndpoint = '/listappointments';
  static const String bookAppointmentEndpoint = '/appointments';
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
  static const String getReviewsEndpoint = '/reviews/list';
  static const String createReviewEndpoint = '/reviews';
  
  // OTP Endpoints
  static const String sendMobileOtpEndpoint = '/otp/send-mobile';
  static const String verifyMobileOtpEndpoint = '/otp/verify-mobile';

  // Professionals Endpoints (NIVARA V2)
  static const String professionalsStatsEndpoint = '/professionals/stats/summary';
  static const String professionalsAllEndpoint = '/professionals/all';

  // Wellness Endpoints
  static const String logWellnessEndpoint = '/wellness/log';
  static const String getWellnessSummaryEndpoint = '/wellness/summary';

  // Wallet Transactions
  static const String walletTransactionsEndpoint = '/wallet/transactions';
  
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
  static const int connectionTimeout = 60000; // 60 seconds for Render cold starts
  static const int receiveTimeout = 60000; // 60 seconds
  
  // User Roles
  static const String rolePatient = 'patient';
  static const String roleDoctor = 'doctor';
  static const String roleCounselor = 'counselor';
  static const String roleAdmin = 'admin';
  static const String roleMindHealer = 'mind_healer';
}
