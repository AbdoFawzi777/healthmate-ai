import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'app_title': 'HealthMate AI',
      'app_subtitle': 'Calibrated Machine Learning Risk Estimation',
      'online': 'Online',
      'offline': 'Offline',
      'disclaimer': 'This is not a medical diagnosis. Consult a doctor.',
      'disclaimer_long': 'This AI tool is designed for educational and informational risk assessment only. It does not replace professional medical advice, diagnosis, or treatment.',
      'home': 'Home',
      'models': 'Risk Estimation Models',
      'history': 'History',
      'performance': 'Model Performance',
      'settings': 'Settings',
      'diabetes_title': 'Diabetes Risk Estimation',
      'diabetes_desc': 'Estimate statistical risk of Type 2 Diabetes using metabolic markers.',
      'heart_title': 'Heart Disease Risk Estimation',
      'heart_desc': 'Estimate cardiovascular risk likelihood based on exercise test indicators.',
      'sleep_title': 'Sleep Pattern Risk Estimation',
      'sleep_desc': 'Estimate risk of Sleep Apnea or Insomnia patterns from vitals and lifestyle.',
      'check_now': 'Start Assessment',
      'recent_checks': 'Recent Risk Checks',
      'view_all': 'View All',
      'risk_low': 'Low Risk',
      'risk_medium': 'Moderate Risk',
      'risk_high': 'High Risk',
      'risk_score': 'Risk Score',
      'risk_level': 'Risk Category',
      'contributing_factors': 'Top Contributing Biomarkers',
      'medical_explanation': 'Biomarker Interpretation',
      'run_another_test': 'Perform Another Check',
      'clear_history': 'Clear History',
      'no_history': 'No previous health assessments yet.',
      'server_url': 'Backend API Base URL',
      'server_status': 'Server Connection',
      'connected': 'Connected',
      'disconnected': 'Disconnected / Unreachable',
      'test_connection': 'Test Connection',
      'theme_mode': 'Appearance',
      'light': 'Light',
      'dark': 'Dark',
      'system': 'System',
      'language': 'Language',
      'arabic': 'العربية (Arabic)',
      'english': 'English',
      'submit_assessment': 'Calculate Risk Assessment',
      'validation_error': 'Input Error',
      'server_error': 'Server Error',
      'loading_schema': 'Loading assessment form...',
      'evaluating': 'Analyzing biomarkers with calibrated ML pipeline...',
    },
    'ar': {
      'app_title': 'هيلث ميت الذكي',
      'app_subtitle': 'تقدير المخاطر الصحية بالتعلم الآلي المعاير',
      'online': 'متصل',
      'offline': 'غير متصل',
      'disclaimer': 'هذا ليس تشخيصاً طبياً. استشر طبيباً متخصصاً.',
      'disclaimer_long': 'تم تصميم هذا النظام لأغراض التقييم الاسترشادي والتعليمي فقط، ولا يعتبر بديلاً عن الاستشارة أو التشخيص الطبي المتخصص.',
      'home': 'الرئيسية',
      'models': 'نماذج تقدير المخاطر',
      'history': 'السجل السابق',
      'performance': 'أداء النماذج',
      'settings': 'الإعدادات',
      'diabetes_title': 'مؤشر مخاطر السكري',
      'diabetes_desc': 'تقدير احتمالية مخاطر السكري النوع الثاني بناءً على المؤشرات الحيوية.',
      'heart_title': 'مؤشر مخاطر أمراض القلب',
      'heart_desc': 'تقدير احتمالية المخاطر القلبية استناداً إلى نتائج فحوصات الجهد.',
      'sleep_title': 'مؤشر اضطرابات النوم',
      'sleep_desc': 'تقدير احتمالية نمط انقطاع التنفس النومي أو الأرق من نمط الحياة.',
      'check_now': 'بدء الفحص',
      'recent_checks': 'الفحوصات الأخيرة',
      'view_all': 'عرض الكل',
      'risk_low': 'خطورة منخفضة',
      'risk_medium': 'خطورة متوسطة',
      'risk_high': 'خطورة مرتفعة',
      'risk_score': 'درجة الخطورة',
      'risk_level': 'مستوى الخطورة',
      'contributing_factors': 'أبرز المؤشرات الحيوية المؤثرة',
      'medical_explanation': 'تفسير المؤشرات الحيوية',
      'run_another_test': 'إجراء فحص جديد',
      'clear_history': 'مسح السجل',
      'no_history': 'لا توجد فحوصات سابقة حتى الآن.',
      'server_url': 'رابط خادم التحليل (API)',
      'server_status': 'حالة الاتصال بالخادم',
      'connected': 'متصل',
      'disconnected': 'غير متصل / الخادم متوقف',
      'test_connection': 'اختبار الاتصال',
      'theme_mode': 'المظهر',
      'light': 'فاتح',
      'dark': 'داكن',
      'system': 'تلقائي (حسب النظام)',
      'language': 'اللغة',
      'arabic': 'العربية (Arabic)',
      'english': 'English',
      'submit_assessment': 'تقدير المخاطر الصحية',
      'validation_error': 'خطأ في المدخلات',
      'server_error': 'خطأ في الاتصال بالخادم',
      'loading_schema': 'جاري تحميل نموذج الفحص...',
      'evaluating': 'جاري تحليل البيانات بواسطة خطوط المعايرة الاحتمالية...',
    },
  };

  String tr(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
