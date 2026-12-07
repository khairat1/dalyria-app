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
