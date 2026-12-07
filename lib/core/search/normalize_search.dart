/// Normalizes text for searching and matching. Displayed names never change.
///
/// MUST give the same result as the SQL function `public.normalize_search`
/// (supabase/001_core_tables.sql). Shared test cases:
/// supabase/normalize_search_cases.txt (see test/normalize_search_test.dart).
///
/// Rules: remove Arabic diacritics (U+064B-U+065F, U+0670) and tatweel
/// (U+0640); أ إ آ ٱ -> ا; ة -> ه; ى -> ي; Arabic-Indic and Persian digits
/// -> 0-9; lower case; spaces collapsed and trimmed.
String normalizeSearch(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    // Diacritics and tatweel: removed.
    if ((rune >= 0x064B && rune <= 0x065F) ||
        rune == 0x0670 ||
        rune == 0x0640) {
      continue;
    }
    if (rune == 0x0623 || // أ
        rune == 0x0625 || // إ
        rune == 0x0622 || // آ
        rune == 0x0671) {
      // ٱ
      buffer.writeCharCode(0x0627); // ا
    } else if (rune == 0x0629) {
      buffer.writeCharCode(0x0647); // ة -> ه
    } else if (rune == 0x0649) {
      buffer.writeCharCode(0x064A); // ى -> ي
    } else if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + (rune - 0x0660)); // Arabic-Indic digits
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + (rune - 0x06F0)); // Persian digits
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString().toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}
