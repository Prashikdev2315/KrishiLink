import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translator/translator.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'English';
  final GoogleTranslator _translator = GoogleTranslator();

  // Cache for translations to avoid repeated API calls
  final Map<String, Map<String, String>> _translationCache = {};

  String get currentLanguage => _currentLanguage;

  // Language code mapping
  final Map<String, String> _languageCodes = {
    'English': 'en',
    'Hindi': 'hi',
    'Bengali': 'bn',
    'Marathi': 'mr',
    'Telugu': 'te',
    'Tamil': 'ta',
    'Gujarati': 'gu',
    'Urdu': 'ur',
    'Kannada': 'kn',
  };

  // Load saved language on app start
  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('selected_language') ?? 'English';
    notifyListeners();
  }

  // Change language
  Future<void> changeLanguage(String language) async {
    _currentLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', language);
    notifyListeners();
  }

  // ✅ AUTO-TRANSLATE any text to current language
  Future<String> translate(String englishText) async {
    // If English, return as is
    if (_currentLanguage == 'English') {
      return englishText;
    }

    // Check cache first
    if (_translationCache[_currentLanguage]?.containsKey(englishText) == true) {
      return _translationCache[_currentLanguage]![englishText]!;
    }

    try {
      // Get language code
      String targetLangCode = _languageCodes[_currentLanguage] ?? 'en';

      // Translate using Google Translate
      var translation = await _translator.translate(
        englishText,
        from: 'en',
        to: targetLangCode,
      );

      // Cache the translation
      _translationCache[_currentLanguage] ??= {};
      _translationCache[_currentLanguage]![englishText] = translation.text;

      return translation.text;
    } catch (e) {
      print('Translation error: $e');
      return englishText; // Fallback to English on error
    }
  }

  // ✅ Synchronous translate (uses cache or returns English)
  String translateSync(String englishText) {
    if (_currentLanguage == 'English') {
      return englishText;
    }

    // Return cached translation or original text
    return _translationCache[_currentLanguage]?[englishText] ?? englishText;
  }
}