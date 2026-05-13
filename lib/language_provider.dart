import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_translations.dart';

/// Manages the active UI language fully offline using [AppTranslations].
/// No external API is called — all translations are bundled in the app.
class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'English';

  String get currentLanguage => _currentLanguage;

  /// Languages supported offline (backed by AppTranslations).
  static const List<String> supportedLanguages = [
    'English',
    'Hindi',
    'Marathi',
    'Tamil',
  ];

  // ── Persistence ────────────────────────────────────────────────────────────

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('selected_language') ?? 'English';
    _currentLanguage =
        supportedLanguages.contains(saved) ? saved : 'English';
    notifyListeners();
  }

  Future<void> changeLanguage(String language) async {
    if (!supportedLanguages.contains(language)) return;
    _currentLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', language);
    notifyListeners();
  }

  // ── Translation helpers ────────────────────────────────────────────────────

  /// Returns the translated string for [key] in the current language.
  /// Falls back to English, then the key itself.
  String t(String key) => AppTranslations.translate(key, _currentLanguage);

  /// Alias kept for backwards-compatibility with existing call-sites.
  String translateSync(String englishText) {
    // Try to find by English value first, then treat as key.
    final engMap = AppTranslations.translations['English'] ?? {};
    final matches = engMap.entries
        .where((e) => e.value == englishText)
        .map((e) => e.key)
        .toList();
    final key = matches.isNotEmpty ? matches.first : null;
    if (key != null) return AppTranslations.translate(key, _currentLanguage);
    return AppTranslations.translate(englishText, _currentLanguage);
  }

  /// Async variant — immediately resolved (no network needed).
  Future<String> translate(String englishText) async =>
      translateSync(englishText);
}