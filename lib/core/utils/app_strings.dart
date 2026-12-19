class AppStrings {
  AppStrings._();

  static String tr(String lang, String key) {
    final isUrdu = lang == 'Urdu';
    return isUrdu ? (_ur[key] ?? _en[key] ?? key) : (_en[key] ?? key);
  }

  static const Map<String, String> _en = {
    'hello': 'Hello',
    'tagline_sub': 'Let’s make our roads safer together.',
    'spotted_hazard': 'Spotted a road hazard?',
    'report_hazard': 'Report a Hazard',
    'explore_hazards': 'Explore Hazards',
    'quick_access': 'Quick Access',
    'explore_map': 'Explore Hazard Map',
    'my_reports': 'My Reports',
    'my_profile': 'My Profile',
    'recent_reports': 'Recent Reports',
    'personal_info': 'Personal Information',
    'app_settings': 'App Settings',
    'help_support': 'Help & Support',
    'logout': 'Logout',
    'appearance': 'Appearance',
    'notifications': 'Notifications',
    'language': 'Language',
    'security': 'Security',
    'privacy': 'Privacy & Permissions',
    'change_password': 'Change Password',
    'account': 'Account',
    'home_tab': 'Home',
    'explore_tab': 'Explore',
    'report_tab': 'Report',
    'reports_tab': 'Reports',
    'profile_tab': 'Profile',
  };

  static const Map<String, String> _ur = {
    'hello': 'السلام علیکم',
    'tagline_sub': 'آئیے مل کر اپنی سڑکوں کو محفوظ بنائیں۔',
    'spotted_hazard': 'کیا سڑک پر کوئی خطرہ دیکھا؟',
    'report_hazard': 'خطرے کی رپورٹ کریں',
    'explore_hazards': 'سڑک کے خطرات دیکھیں',
    'quick_access': 'فوری رسائی',
    'explore_map': 'خطرات کا نقشہ دیکھیں',
    'my_reports': 'میری رپورٹس',
    'my_profile': 'میری پروفائل',
    'recent_reports': 'حالیہ رپورٹس',
    'personal_info': 'ذاتی معلومات',
    'app_settings': 'ایپ سیٹنگز',
    'help_support': 'مدد اور سپورٹ',
    'logout': 'لاگ آؤٹ',
    'appearance': 'تھیم اور ظاہری شکل',
    'notifications': 'اطلاعات (نوٹیفکیشنز)',
    'language': 'زبان',
    'security': 'سیکیورٹی',
    'privacy': 'پرائیویسی اور اجازتیں',
    'change_password': 'پاس ورڈ تبدیل کریں',
    'account': 'اکاؤنٹ',
    'home_tab': 'ہوم',
    'explore_tab': 'نقشہ',
    'report_tab': 'رپورٹ',
    'reports_tab': 'رپورٹس',
    'profile_tab': 'پروفائل',
  };
}
