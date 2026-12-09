import '../language/app_language.dart';

const double kPassSimilarity = 0.8;

// Deja kana, kanji y dígitos. Pasa katakana a hiragana y quita el resto.
String normalizeJa(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 0x30A1 && rune <= 0x30F6) {
      buffer.writeCharCode(rune - 0x60);
    } else if (rune >= 0x3041 && rune <= 0x3096) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0x4E00 && rune <= 0x9FFF) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0x30 && rune <= 0x39) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0xFF10 && rune <= 0xFF19) {
      buffer.writeCharCode(rune - 0xFF10 + 0x30);
    }
  }
  return buffer.toString();
}

// Coreano: deja sílabas hangul, jamo y dígitos; ignora espacios y signos.
String normalizeKo(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 0xAC00 && rune <= 0xD7A3) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0x3131 && rune <= 0x318E) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0x30 && rune <= 0x39) {
      buffer.writeCharCode(rune);
    } else if (rune >= 0xFF10 && rune <= 0xFF19) {
      buffer.writeCharCode(rune - 0xFF10 + 0x30);
    }
  }
  return buffer.toString();
}

// Normaliza según el idioma activo.
String normalizeText(String text) {
  switch (LanguageStore.instance.current.code) {
    case 'ko':
      return normalizeKo(text);
    default:
      return normalizeJa(text);
  }
}

// 1.0 = idéntico, 0.0 = completamente distinto.
double similarity(String a, String b) {
  final ra = a.runes.toList();
  final rb = b.runes.toList();
  if (ra.isEmpty && rb.isEmpty) return 1.0;
  final maxLen = ra.length > rb.length ? ra.length : rb.length;
  return 1.0 - _levenshtein(ra, rb) / maxLen;
}

int _levenshtein(List<int> a, List<int> b) {
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final curr = List<int>.filled(b.length + 1, 0);
    curr[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      final deletion = prev[j] + 1;
      final insertion = curr[j - 1] + 1;
      final substitution = prev[j - 1] + cost;
      curr[j] = [deletion, insertion, substitution].reduce(
        (x, y) => x < y ? x : y,
      );
    }
    prev = curr;
  }
  return prev[b.length];
}

class MatchResult {
  const MatchResult(this.score, this.heard);

  final double score;
  final String heard;
}

// Compara cada lo escuchado contra cada forma aceptada y se queda con la mejor.
MatchResult bestMatch(List<String> heard, List<String> accepted) {
  final targets = accepted.map(normalizeText).where((t) => t.isNotEmpty).toList();
  var best = MatchResult(0, heard.isEmpty ? '' : heard.first);
  for (final candidate in heard) {
    final normalized = normalizeText(candidate);
    if (normalized.isEmpty) continue;
    for (final target in targets) {
      final score = similarity(normalized, target);
      if (score > best.score) best = MatchResult(score, candidate);
    }
  }
  return best;
}
