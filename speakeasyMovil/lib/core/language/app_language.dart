import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Un alfabeto o escritura que se muestra como pestaña en Abecedarios.
// filePrefix filtra los archivos de assets/content/<idioma>/kana/.
class ScriptTab {
  const ScriptTab(this.label, this.filePrefix);

  final String label;
  final String filePrefix;
}

class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.adjective,
    required this.voiceAdjective,
    required this.ttsLocale,
    required this.sttPrefix,
    required this.progressKey,
    required this.tagline,
    required this.alphabetSubtitle,
    required this.blurb,
    required this.scripts,
    this.hasKanji = false,
    this.hasStrokes = false,
    this.storiesFile,
    this.available = true,
  });

  final String code;
  final String name; // "Japonés"
  final String nativeName; // "日本語"
  final String adjective; // "japonés" (para "Escribe en japonés")
  final String voiceAdjective; // "japonesa" (para "voz japonesa")
  final String ttsLocale;
  final String sttPrefix;
  final String progressKey;
  final String tagline;
  final String alphabetSubtitle;
  final String blurb; // frase corta para la pantalla de bienvenida
  final List<ScriptTab> scripts;
  final bool hasKanji;
  final bool hasStrokes;
  final String? storiesFile;
  final bool available;

  bool get hasStories => storiesFile != null;

  String get noVoiceMessage =>
      'Tu teléfono no tiene una voz $voiceAdjective instalada.';

  static const ja = AppLanguage(
    code: 'ja',
    name: 'Japonés',
    nativeName: '日本語',
    adjective: 'japonés',
    voiceAdjective: 'japonesa',
    ttsLocale: 'ja-JP',
    sttPrefix: 'ja',
    // Clave original: así no se pierde el progreso de quien ya usaba la app.
    progressKey: 'speakeasy_progress_v1',
    tagline: 'Aprende japonés como se habla de verdad.',
    alphabetSubtitle: 'Hiragana y katakana por unidades',
    blurb: 'Hiragana, katakana, kanji y 12 lecciones',
    scripts: [ScriptTab('Hiragana', 'hiragana'), ScriptTab('Katakana', 'katakana')],
    hasKanji: true,
    hasStrokes: true,
    storiesFile: 'cuentos_hiragana.json',
  );

  static const ko = AppLanguage(
    code: 'ko',
    name: 'Coreano',
    nativeName: '한국어',
    adjective: 'coreano',
    voiceAdjective: 'coreana',
    ttsLocale: 'ko-KR',
    sttPrefix: 'ko',
    progressKey: 'speakeasy_progress_v1_ko',
    tagline: 'Aprende coreano como se habla de verdad.',
    alphabetSubtitle: 'Hangul: vocales y consonantes',
    blurb: 'Hangul y lecciones de muestra',
    scripts: [ScriptTab('Hangul', 'hangul')],
  );

  // Aún sin contenido: se muestra como "Próximamente".
  static const zh = AppLanguage(
    code: 'zh',
    name: 'Chino',
    nativeName: '中文',
    adjective: 'chino',
    voiceAdjective: 'china',
    ttsLocale: 'zh-CN',
    sttPrefix: 'zh',
    progressKey: 'speakeasy_progress_v1_zh',
    tagline: 'Aprende chino como se habla de verdad.',
    alphabetSubtitle: 'Pinyin y tonos',
    blurb: 'Pinyin, tonos y caracteres',
    scripts: [],
    available: false,
  );

  static const List<AppLanguage> all = [ja, ko, zh];

  static AppLanguage byCode(String? code) {
    for (final language in all) {
      if (language.code == code && language.available) return language;
    }
    return ja;
  }
}

// Idioma activo. Por defecto es japonés, así la app sigue igual que antes.
class LanguageStore extends ChangeNotifier {
  LanguageStore._();

  static final LanguageStore instance = LanguageStore._();

  static const String _storageKey = 'speakeasy_language_v1';

  AppLanguage _current = AppLanguage.ja;
  bool _chosen = false;
  SharedPreferences? _prefs;

  AppLanguage get current => _current;

  // false hasta que la persona elige su idioma por primera vez.
  bool get hasChosen => _chosen;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    final saved = prefs.getString(_storageKey);
    _current = AppLanguage.byCode(saved);
    // Quien ya estudiaba japonés antes de esta versión no vuelve a ver la bienvenida.
    _chosen = saved != null || prefs.containsKey(AppLanguage.ja.progressKey);
  }

  Future<void> select(AppLanguage language) async {
    if (!language.available) return;
    if (_chosen && language.code == _current.code) return;
    _current = language;
    _chosen = true;
    notifyListeners();
    await _prefs?.setString(_storageKey, language.code);
  }
}