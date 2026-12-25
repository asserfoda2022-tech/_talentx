import 'en.dart';

/// Current UI language. Changed only through AppState.toggleLanguage().
bool gEnglish = false;

/// Picks the Arabic or English version of a UI string.
String tr(String ar, String en) => gEnglish ? en : ar;

/// Translates stored/data text; anything typed by users is shown as is.
String td(String text) => gEnglish ? (kEn[text] ?? text) : text;
