import 'package:material_ui/material_ui.dart';

/// True when the app is showing Arabic.
bool isArabic(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

/// Picks the Arabic or English text. Falls back to Arabic when the English
/// text is missing, because Arabic is always filled in.
String pickText(BuildContext context, String ar, String? en) {
  if (isArabic(context)) return ar;
  return (en == null || en.trim().isEmpty) ? ar : en;
}

/// "5 places" / "٥ أماكن". Arabic number words follow the usual rules.
String placesCountText(BuildContext context, int n) {
  if (isArabic(context)) {
    if (n == 0) return 'لا أماكن';
    if (n == 1) return 'مكان واحد';
    if (n == 2) return 'مكانان';
    if (n <= 10) return '$n أماكن';
    return '$n مكاناً';
  }
  return n == 1 ? '1 place' : '$n places';
}
