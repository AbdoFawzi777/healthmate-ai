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
      'app_subtitle': 'Educational Risk Estimation',
      'online': 'Online',
      'offline': 'Offline',
      'disclaimer': 'This is not a medical diagnosis. Consult a doctor.',
      'disclaimer_long':
          'This AI tool is designed for educational and informational risk assessment only. It does not replace professional medical advice, diagnosis, or treatment.',
      'learn_more': 'Learn more',
      'home': 'Home',
      'models_tab': 'Models',
      'history': 'History',
      'settings': 'Settings',
      'models': 'Risk Estimation Models',
      'diabetes_title': 'Diabetes Risk',
      'diabetes_short': 'Diabetes Check',
      'diabetes_desc': 'Metabolic risk estimate from glucose, BMI, and age.',
      'heart_title': 'Heart Disease Risk',
      'heart_short': 'Heart Check',
      'heart_desc': 'Cardiovascular risk estimate from vitals and exercise markers.',
      'sleep_title': 'Sleep Pattern Risk',
      'sleep_short': 'Sleep Check',
      'sleep_desc': 'Sleep Apnea or Insomnia risk estimate from lifestyle & vitals.',
      'start': 'Start',
      'recent_checks': 'Last Check',
      'view_all': 'View all',
      'chip_glucose': 'Glucose',
      'chip_bmi': 'BMI',
      'chip_insulin': 'Insulin',
      'chip_age': 'Age',
      'chip_bp': 'Blood Pressure',
      'chip_cp': 'Chest Pain',
      'chip_ca': 'Fluoroscopy',
      'chip_st': 'ST Depression',
      'chip_steps': 'Daily Steps',
      'about_form': 'About this form',
      'reset_demo': 'Reset to demo values',
      'lab_test': 'Lab test',
      'use_demo': 'Use demo value',
      'section_basics': 'Basics',
      'section_vitals': 'Vitals & Measurements',
      'section_labs': 'Lab & Clinical Values',
      'submit_assessment': 'Calculate Risk',
      'evaluating': 'Analyzing biomarkers...',
      'loading_schema': 'Loading form...',
      'result_title': 'Assessment Result',
      'risk_score': 'Risk Score',
      'risk_low': 'Low Risk',
      'risk_medium': 'Moderate Risk',
      'risk_high': 'High Risk',
      'what_influenced': 'What influenced this result',
      'what_to_do_next': 'What to do next',
      'next_steps_body':
          'Discuss these numbers with a qualified healthcare professional. This educational estimate is not a medical diagnosis.',
      'how_reliable': 'How reliable is this?',
      'sleep_reliability_summary':
          'Experimental model trained on 89 synthetic records and tested on 27 samples (low Insomnia sensitivity).',
      'run_another_test': 'New check',
      'perf_title': 'Model Report Card',
      'perf_plain_intro': 'Plain-language screening summary at the served threshold.',
      'technical_details': 'Technical details',
      'clear_history': 'Clear',
      'no_history': 'No assessments yet',
      'no_history_sub': 'Completed risk checks will appear here for quick reference.',
      'deleted_item': 'Assessment removed',
      'undo': 'Undo',
      'server_url': 'API Base URL',
      'server_status': 'Connection',
      'connected': 'Connected',
      'disconnected': 'Disconnected',
      'test_connection': 'Test connection',
      'theme_mode': 'Appearance',
      'light': 'Light',
      'dark': 'Dark',
      'system': 'System',
      'language': 'Language',
      'arabic': 'العربية',
      'english': 'English',
      'about_section': 'About & Disclaimer',
      'server_error': 'Connection Problem',
      'retry': 'Retry',
      'details': 'Details',
    },
    'ar': {
      'app_title': 'هيلث ميت الذكي',
      'app_subtitle': 'تقدير تعليمي للمخاطر الصحية',
      'online': 'متصل',
      'offline': 'غير متصل',
      'disclaimer': 'هذا ليس تشخيصاً طبياً. استشر طبيباً.',
      'disclaimer_long':
          'تم تصميم هذه الأداة لأغراض التقييم التعليمي والاسترشادي فقط، ولا تُغني عن استشارة الطبيب أو التشخيص الطبي المتخصص.',
      'learn_more': 'اعرف المزيد',
      'home': 'الرئيسية',
      'models_tab': 'النماذج',
      'history': 'السجل',
      'settings': 'الإعدادات',
      'models': 'نماذج تقدير المخاطر',
      'diabetes_title': 'مخاطر السكري',
      'diabetes_short': 'فحص السكري',
      'diabetes_desc': 'تقدير احتمالية السكري من الغلوكوز والكتلة والعمر.',
      'heart_title': 'مخاطر القلب',
      'heart_short': 'فحص القلب',
      'heart_desc': 'تقدير المخاطر القلبية من المؤشرات الحيوية واختبار الجهد.',
      'sleep_title': 'اضطرابات النوم',
      'sleep_short': 'فحص النوم',
      'sleep_desc': 'تقدير نمط انقطاع التنفس النومي أو الأرق من نمط الحياة.',
      'start': 'ابدأ',
      'recent_checks': 'آخر فحص',
      'view_all': 'عرض الكل',
      'chip_glucose': 'الغلوكوز',
      'chip_bmi': 'مؤشر الكتلة',
      'chip_insulin': 'الأنسولين',
      'chip_age': 'العمر',
      'chip_bp': 'ضغط الدم',
      'chip_cp': 'ألم الصدر',
      'chip_ca': 'التنظير التألقي',
      'chip_st': 'انخفاض ST',
      'chip_steps': 'الخطوات اليومية',
      'about_form': 'حول هذا النموذج',
      'reset_demo': 'استعادة القيم التجريبية',
      'lab_test': 'فحص مخبري',
      'use_demo': 'استخدم القيمة التجريبية',
      'section_basics': 'البيانات الأساسية',
      'section_vitals': 'المؤشرات الحيوية',
      'section_labs': 'الفحوصات المخبرية',
      'submit_assessment': 'احسب المخاطر',
      'evaluating': 'جاري تحليل المؤشرات...',
      'loading_schema': 'جاري تحميل النموذج...',
      'result_title': 'نتيجة التقييم',
      'risk_score': 'درجة الخطورة',
      'risk_low': 'خطورة منخفضة',
      'risk_medium': 'خطورة متوسطة',
      'risk_high': 'خطورة مرتفعة',
      'what_influenced': 'ما الذي أثّر على هذه النتيجة',
      'what_to_do_next': 'الخطوة التالية',
      'next_steps_body':
          'ناقش هذه الأرقام مع طبيب مختص. هذا التقدير التعليمي ليس تشخيصاً طبياً.',
      'how_reliable': 'ما مدى موثوقية هذه النتيجة؟',
      'sleep_reliability_summary':
          'نموذج تجريبي درّب على 89 سجلاً اصطناعياً واختُبر على 27 عينة (حساسية منخفضة للأرق).',
      'run_another_test': 'فحص جديد',
      'perf_title': 'بطاقة أداء النماذج',
      'perf_plain_intro': 'ملخص مبسّط لأداء النموذج عند عتبة التشغيل المعتمدة.',
      'technical_details': 'التفاصيل التقنية',
      'clear_history': 'مسح',
      'no_history': 'لا توجد فحوصات بعد',
      'no_history_sub': 'ستظهر الفحوصات المكتملة هنا للرجوع إليها بسرعة.',
      'deleted_item': 'تم حذف الفحص',
      'undo': 'تراجع',
      'server_url': 'رابط الخادم (API)',
      'server_status': 'الاتصال',
      'connected': 'متصل',
      'disconnected': 'غير متصل',
      'test_connection': 'اختبار الاتصال',
      'theme_mode': 'المظهر',
      'light': 'فاتح',
      'dark': 'داكن',
      'system': 'النظام',
      'language': 'اللغة',
      'arabic': 'العربية',
      'english': 'English',
      'about_section': 'حول التطبيق وإخلاء المسؤولية',
      'server_error': 'مشكلة في الاتصال',
      'retry': 'إعادة المحاولة',
      'details': 'التفاصيل',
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
