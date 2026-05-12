// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  static const String baseUrl = 'http://3.26.10.0:8080';
  static const String appName = 'MedApp';
  static const String tokenKey = 'auth_token';
  static const String userRoleKey = 'user_role';
  static const String userIdKey = 'user_id';

  // Roles
  static const String roleDoctor = 'DOCTOR';
  static const String rolePatient = 'PATIENT';
  static const String roleNurse = 'NURSE';

  // Pagination
  static const int defaultPageSize = 20;
  static const int defaultPage = 0;

  // Date formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = "yyyy-MM-dd'T'HH:mm:ss";
  static const String displayDateFormat = 'dd MMM yyyy';
  static const String displayDateTimeFormat = 'dd MMM yyyy, hh:mm a';
}

class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String googleAuth = '/auth/google';
  static const String appleAuth = '/auth/apple';
  static const String checkEmail = '/auth/check-email';
  static const String checkUsername = '/auth/check-username';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String verify = '/auth/verify';
  static const String me = '/auth/me';
  static const String test = '/test';

  // Doctor
  static const String doctorDashboard = '/doctor/dashboard';

  // Nurse
  static const String nurseDashboard = '/nurse/dashboard';
  static const String nurseWardPatients = '/nurse/ward-patients';
  static const String nurseNotes = '/nurse/notes';

  // Patients
  static const String patients = '/patients';
  static const String patientSearch = '/patients/search';

  // Diagnoses
  static const String diagnoses = '/diagnoses';

  // Prescriptions
  static const String prescriptions = '/prescriptions';

  // Vitals
  static const String vitals = '/vitals';

  // Queue
  static const String queue = '/queue';

  // Tasks
  static const String tasks = '/tasks';

  // Billing
  static const String billingPatientSearch = '/billing/patients/search';
  static const String billingInvoices = '/billing/invoices';
  static const String insuranceProviders = '/insurance/providers';
}
