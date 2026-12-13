class AppConstants {
  AppConstants._();

  static const String appName = 'RoadFix AI';

  static const String appTagline = 'Building Safer Roads, Together.';

  static const String appVersion = '1.0.0';

  static const int duplicateDistanceMeters = 50;

  static const List<String> hazardTypes = [
    'Pothole',
    'Crack',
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
