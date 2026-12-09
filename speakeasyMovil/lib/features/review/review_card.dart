import '../../data/content_repository.dart';
import '../../data/models/kana_character.dart';
import '../../data/progress_store.dart';

// Una tarjeta de repaso: por ahora solo caracteres de kana (ver nota en
// review_page.dart sobre por qué el vocabulario de las lecciones queda
// para una siguiente iteración).
class ReviewCard {
  const ReviewCard({
    required this.key,
    required this.front,
    required this.back,
    required this.extra,
  });

  final String key;
  final String front;
  final String back;
  final String extra;
}

// Junta los caracteres de todas las etapas de kana ya desbloqueadas del
// idioma activo, sin repetidos. Es el mismo criterio que usa la versión
// web (reviewPool en app.js): solo se repasa lo que ya se puede practicar.
Future<List<ReviewCard>> loadReviewPool() async {
  const repo = ContentRepository();
  final store = ProgressStore.instance;
  final cards = <String, ReviewCard>{};

  for (final unit in kanaUnits) {
    if (!store.isUnlocked(unit.requires)) continue;
    final set = await repo.loadKana(unit.file);
    for (final c in set.characters.where(
      (c) => unit.groups.contains(c.group),
    )) {
      cards[c.char] = ReviewCard(
        key: c.char,
        front: c.char,
        back: c.romaji,
        extra: '${c.word} · ${c.wordReading} — ${c.meaning}',
      );
    }
  }
  return cards.values.toList();
}
