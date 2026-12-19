class AppStrings {
  AppStrings._();

  static String tr(String lang, String key) {
    final isUrdu = lang == 'Urdu';
    return isUrdu ? (_ur[key] ?? _en[key] ?? key) : (_en[key] ?? key);
  }

  static const Map<String, String> _en = {
    // Nav Tabs
    'home_tab': 'Home',
    'explore_tab': 'Explore',
    'report_tab': 'Report',
    'reports_tab': 'Reports',
    'profile_tab': 'Profile',

    // Home Screen
    'hello': 'Hello',
    'tagline_sub': 'Let’s make our roads safer together.',
    'spotted_hazard': 'Spotted a road hazard?',
    'hero_desc': 'Your report can help make streets safer for everyone. Capture it and let your community know.',
    'report_hazard': 'Report a Hazard',
    'explore_hazards': 'Explore Hazards',
    'know_what_to_look': 'Know what to look for on the road',
    'potholes': 'Potholes',
    'potholes_sub': 'Road holes',
    'cracks': 'Cracks',
    'cracks_sub': 'Surface damage',
    'debris': 'Debris',
    'debris_sub': 'Road obstacles',
    'quick_access': 'Quick Access',
    'shortcuts_sub': 'Your RoadFix AI shortcuts',
    'explore_map': 'Explore Hazard Map',
    'explore_map_sub': 'Discover road issues around you',
    'my_reports': 'My Reports',
    'my_reports_sub': 'View and track your submissions',
    'my_profile': 'My Profile',
    'my_profile_sub': 'Account details and preferences',
    'recent_reports': 'Recent Reports',
    'view_all': 'View all',
    'no_reports_title': 'Your reports will appear here',
    'no_reports_sub': 'Submit your first road hazard report to get started.',
    'create_report': 'Create a report',
    'footer_tagline': 'Building Safer Roads, Together.',

    // Create Report Screen
    'make_roads_safer': 'Make your roads safer.',
    'report_page_sub':
        'Add a photo—AI will auto-fill hazard details and priority.',
    'add_photo_title': 'Add Road Hazard Photo',
    'add_photo_sub':
        'Take a clear photo of the pothole, crack, or road debris.',
    'camera': 'Camera',
    'gallery': 'Gallery',
    'retake': 'Retake',
    'change': 'Change',
    'hazard_location': 'Hazard Location (GPS)',
    'search_select_gps': 'Search / Select GPS',
    'change_location': 'Change Location',
    'live_gps': 'Live GPS',
    'hazard_category': 'Hazard Category',
    'estimated_severity': 'Estimated Severity',
    'description': 'Description',
    'description_hint':
        'AI will auto-fill or you can describe the road damage...',
    'submit_report': 'Submit Hazard Report',
    'submitting_report': 'Submitting Report...',

    // History / Reports Screen
    'no_reports_yet': 'No reports found yet',
    'reports_appear_hint': 'Submitted reports will appear here in real time.',

    // Profile & Settings
    'citizen_account': 'Citizen Account',
    'account_settings': 'Account Settings',
    'personal_info': 'Personal Information',
    'personal_info_sub': 'Manage your account details',
    'app_settings': 'App Settings',
    'app_settings_sub': 'Theme, notifications, language & password',
    'help_support': 'Help & Support',
    'help_support_sub': 'FAQs, support & about app',
    'logout': 'Logout',
    'appearance': 'Appearance',
    'notifications': 'Notifications',
    'language': 'Language',
    'security': 'Security',
    'privacy': 'Privacy & Permissions',
    'change_password': 'Change Password',
    'account': 'Account',
  };

  static const Map<String, String> _ur = {
    // Nav Tabs
    'home_tab': 'ہوم',
    'explore_tab': 'نقشہ',
    'report_tab': 'رپورٹ',
    'reports_tab': 'رپورٹس',
    'profile_tab': 'پروفائل',

    // Home Screen
    'hello': 'السلام علیکم',
    'tagline_sub': 'آئیے مل کر اپنی سڑکوں کو محفوظ بنائیں۔',
    'spotted_hazard': 'کیا سڑک پر کوئی خطرہ دیکھا؟',
    'hero_desc': 'آپ کی رپورٹ سڑکوں کو سب کے لیے محفوظ بنا سکتی ہے۔ تصویر لیں اور آگاہ کریں۔',
    'report_hazard': 'خطرے کی رپورٹ کریں',
    'explore_hazards': 'سڑک کے خطرات دیکھیں',
    'know_what_to_look': 'سڑک پر کن خطرات کی نشاندہی کرنی ہے',
    'potholes': 'گڑھے',
    'potholes_sub': 'سڑک کے گڑھے',
    'cracks': 'دراڑیں',
    'cracks_sub': 'سطح کی ٹوٹ پھوٹ',
    'debris': 'ملبہ / کچرا',
    'debris_sub': 'سڑک کی رکاوٹیں',
    'quick_access': 'فوری رسائی',
    'shortcuts_sub': 'روڈ فکس اے آئی کے شارٹ کٹس',
    'explore_map': 'خطرات کا نقشہ دیکھیں',
    'explore_map_sub': 'اپنے اردگرد سڑک کے مسائل دیکھیں',
    'my_reports': 'میری رپورٹس',
    'my_reports_sub': 'اپنی جمع کرائی گئی رپورٹس دیکھیں',
    'my_profile': 'میری پروفائل',
    'my_profile_sub': 'اکاؤنٹ کی تفصیلات اور ترجیحات',
    'recent_reports': 'حالیہ رپورٹس',
    'view_all': 'سب دیکھیں',
    'no_reports_title': 'آپ کی رپورٹس یہاں نظر آئیں گی',
    'no_reports_sub': 'شروع کرنے کے لیے اپنی پہلی رپورٹ جمع کروائیں۔',
    'create_report': 'نئی رپورٹ بنائیں',
    'footer_tagline': 'مل کر محفوظ سڑکیں بنائیں۔',

    // Create Report Screen
    'make_roads_safer': 'اپنی سڑکوں کو محفوظ بنائیں۔',
    'report_page_sub':
        'تصویر شامل کریں—اے آئی ماڈل خود تفصیلات اور ترجیح بھر دے گا۔',
    'add_photo_title': 'سڑک کے خطرے کی تصویر شامل کریں',
    'add_photo_sub': 'گڑھے، دراڑ یا ملبے کی واضح تصویر لیں۔',
    'camera': 'کیمرہ',
    'gallery': 'گیلری',
    'retake': 'دوبارہ لیں',
    'change': 'تبدیل کریں',
    'hazard_location': 'خطرے کا مقام (GPS)',
    'search_select_gps': 'مقام تلاش / منتخب کریں',
    'change_location': 'مقام تبدیل کریں',
    'live_gps': 'لائیو جی پی ایس',
    'hazard_category': 'خطرے کی قسم',
    'estimated_severity': 'خطرے کی شدت (ترجیح)',
    'description': 'تفصیل',
    'description_hint': 'اے آئی خود بھرے گا یا آپ خود تفصیل لکھ سکتے ہیں...',
    'submit_report': 'رپورٹ جمع کروائیں',
    'submitting_report': 'رپورٹ جمع ہو رہی ہے...',

    // History / Reports Screen
    'no_reports_yet': 'ابھی کوئی رپورٹ موجود نہیں',
    'reports_appear_hint': 'جمع کرائی گئی رپورٹس یہاں فوری نظر آئیں گی۔',

    // Profile & Settings
    'citizen_account': 'شہری اکاؤنٹ',
    'account_settings': 'اکاؤنٹ سیٹنگز',
    'personal_info': 'ذاتی معلومات',
    'personal_info_sub': 'اپنے اکاؤنٹ کی تفصیلات سنبھالیں',
    'app_settings': 'ایپ سیٹنگز',
    'app_settings_sub': 'تھیم، اطلاعات، زبان اور پاس ورڈ',
    'help_support': 'مدد اور سپورٹ',
    'help_support_sub': 'سوالات، سپورٹ اور ایپ کے بارے میں',
    'logout': 'لاگ آؤٹ',
    'appearance': 'تھیم اور ظاہری شکل',
    'notifications': 'اطلاعات (نوٹیفکیشنز)',
    'language': 'زبان',
    'security': 'سیکیورٹی',
    'privacy': 'پرائیویسی اور اجازتیں',
    'change_password': 'پاس ورڈ تبدیل کریں',
    'account': 'اکاؤنٹ',
  };
}
