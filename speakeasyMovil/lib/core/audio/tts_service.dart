import 'package:flutter_tts/flutter_tts.dart';

import '../language/app_language.dart';

class TtsService {
  TtsService._();

  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  Future<void>? _ready;
  String? _locale;

  Future<void> _init() => _ready ??= _setup();

  Future<void> _setup() async {
    try {
      await _tts.setSpeechRate(0.4);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {
      // Sin ajustes de voz: speak() devolverá false si algo falla.
    }
  }

  // Cambia la voz solo cuando cambia el idioma activo.
  Future<bool> _ensureLanguage() async {
    final locale = LanguageStore.instance.current.ttsLocale;
    if (_locale == locale) return true;
    try {
      final result = await _tts.setLanguage(locale);
      if (result != 1 && result != true) return false;
      _locale = locale;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Devuelve false si el teléfono no pudo reproducir la voz.
  Future<bool> speak(String text) async {
    try {
      await _init();
      if (!await _ensureLanguage()) return false;
      final result = await _tts.speak(text);
      return result == 1;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
