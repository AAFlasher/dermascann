import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _localizedValues = {
    'en': {
      'settings': 'Settings',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'export_data': 'Export Data',
      'logout': 'Logout',
      'preferences': 'Preferences',
      'personal_info': 'Personal Info',
      'edit_profile': 'Edit Profile',
      'change_password': 'Change Password',
      'delete_account': 'Delete Account',
      'notifications': 'Notifications',
      'education': 'Education',
      'profile': 'Profile',
      'history': 'History',
      'home': 'Home',
    },
    'ar': {
      'settings': 'الإعدادات',
      'dark_mode': 'الوضع المظلم',
      'language': 'اللغة',
      'export_data': 'تصدير البيانات',
      'logout': 'تسجيل الخروج',
      'preferences': 'التفضيلات',
      'personal_info': 'المعلومات الشخصية',
      'edit_profile': 'تعديل الملف الشخصي',
      'change_password': 'تغيير كلمة المرور',
      'delete_account': 'حذف الحساب',
      'notifications': 'التنبيهات',
      'education': 'التعليم',
      'profile': 'الملف الشخصي',
      'history': 'السجل',
      'home': 'الرئيسية',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
