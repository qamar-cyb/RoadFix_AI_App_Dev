class AppConstants {
  AppConstants._();

  static const String appName = 'RoadFix AI';
  static const String appTagline = 'Building Safer Roads, Together';
  static const String appVersion = '1.0.0';

  static const String backendBaseUrl = 'http://192.168.1.15:8000';

  static const String usersCollection = 'users';
  static const String reportsCollection = 'reports';

  static const List<String> hazardTypes = [
    'Pothole',
    'Crack',
    'Drain Hole',
    'Sewer Cover',
    'Garbage / Debris',
  ];

  static const List<String> severityLevels = ['Low', 'Medium', 'High'];

  static const List<String> reportStatuses = [
    'Pending',
    'Verified',
    'Under Repair',
    'Resolved',
    'Rejected',
  ];
}
