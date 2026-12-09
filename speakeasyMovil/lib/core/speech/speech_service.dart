import 'package:speech_to_text/speech_to_text.dart';

import '../language/app_language.dart';

class SpeechService {
  SpeechService._();

  static final SpeechService instance = SpeechService._();

  final SpeechToText _stt = SpeechToText();
  bool _initialized = false;
  String? _locale;
  String? _localeFor; // código del idioma al que corresponde _locale
  void Function()? _onEnd;

  // Devuelve null si todo está listo, o un mensaje para mostrar.
  // Si falla, el siguiente intento vuelve a probar (por ejemplo, tras dar el permiso).
  Future<String?> prepare() async {
    final language = LanguageStore.instance.current;
    try {
      if (!_initialized) {
        final ok = await _stt.initialize(
          onStatus: (status) {
            if (status == SpeechToText.doneStatus ||
                status == SpeechToText.notListeningStatus) {
              _callEnd();
            }
          },
          onError: (_) => _callEnd(),
        );
        if (!ok) {
          return 'No se pudo activar el micrófono. Revisa el permiso del micrófono y que el teléfono tenga el reconocimiento de voz de Google.';
        }
        _initialized = true;
      }

      // La voz se busca de nuevo cuando cambia el idioma.
      if (_localeFor != language.code) {
        _locale = null;
        final locales = await _stt.locales();
        for (final locale in locales) {
          if (locale.localeId.startsWith(language.sttPrefix)) {
            _locale = locale.localeId;
            break;
          }
        }
        _localeFor = language.code;
      }
      if (_locale == null) {
        _localeFor = null;
        return 'Falta la voz ${language.voiceAdjective} para reconocerla. Instálala en los ajustes de voz de Google.';
      }
      return null;
    } catch (_) {
      return 'No se pudo activar el reconocimiento de voz en este teléfono.';
    }
  }

  // onText entrega la mejor transcripción y sus alternativas.
  void listen({
    required void Function(List<String> candidates, bool isFinal) onText,
    required void Function() onEnd,
  }) {
    _onEnd = onEnd;
    _stt.listen(
      listenOptions: SpeechListenOptions(
        localeId: _locale,
        listenFor: const Duration(seconds: 8),
        pauseFor: const Duration(seconds: 2),
      ),
      onResult: (result) {
        final candidates = <String>[result.recognizedWords];
        for (final alt in result.alternates) {
          if (!candidates.contains(alt.recognizedWords)) {
            candidates.add(alt.recognizedWords);
          }
        }
        onText(candidates, result.finalResult);
      },
    );
  }

  Future<void> stop() async {
    _onEnd = null;
    try {
      await _stt.stop();
    } catch (_) {}
  }

  void _callEnd() {
    final callback = _onEnd;
    _onEnd = null;
    callback?.call();
  }
}
