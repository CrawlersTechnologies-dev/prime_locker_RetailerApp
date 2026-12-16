import 'dart:ui' show Locale;

/// One selectable app language.
class AppLanguage {
  const AppLanguage(this.code, this.native, this.english);

  /// ISO code used for the Locale and the ARB file (en, hi, kn, te, ta, ur, mr, gu).
  final String code;

  /// Name in its own script, shown on the language card.
  final String native;

  /// English name, shown as the sub-label.
  final String english;

  Locale get locale => Locale(code);
}

/// The 8 languages the retailer app ships in. Order = how they appear on the picker.
const List<AppLanguage> kAppLanguages = [
  AppLanguage('en', 'English', 'English'),
  AppLanguage('kn', 'ಕನ್ನಡ', 'Kannada'),
  AppLanguage('hi', 'हिंदी', 'Hindi'),
  AppLanguage('te', 'తెలుగు', 'Telugu'),
  AppLanguage('ta', 'தமிழ்', 'Tamil'),
  AppLanguage('ur', 'اردو', 'Urdu'),
  AppLanguage('mr', 'मराठी', 'Marathi'),
  AppLanguage('gu', 'ગુજરાતી', 'Gujarati'),
];

class AppLanguages {
  static const _fallback = AppLanguage('en', 'English', 'English');

  static AppLanguage byCode(String code) =>
      kAppLanguages.firstWhere((l) => l.code == code, orElse: () => _fallback);

  static String nativeName(String code) => byCode(code).native;
}
