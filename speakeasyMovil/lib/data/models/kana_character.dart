import '../../core/language/app_language.dart';

class KanaCharacter {
  final String char;
  final String romaji;
  final String group;
  final String word;
  final String wordReading;
  final String meaning;

  const KanaCharacter({
    required this.char,
    required this.romaji,
    required this.group,
    required this.word,
    required this.wordReading,
    required this.meaning,
  });

  factory KanaCharacter.fromJson(Map<String, dynamic> json) {
    return KanaCharacter(
      char: json['char'] as String,
      romaji: json['romaji'] as String,
      group: (json['group'] as String?) ?? 'basic',
      word: json['word'] as String,
      wordReading: json['wordReading'] as String,
      meaning: json['meaning'] as String,
    );
  }
}

class KanaSet {
  final String set;
  final List<KanaCharacter> characters;

  const KanaSet({required this.set, required this.characters});

  factory KanaSet.fromJson(Map<String, dynamic> json) {
    final list = json['characters'] as List;
    return KanaSet(
      set: json['set'] as String,
      characters: list
          .map((e) => KanaCharacter.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class KanaUnit {
  const KanaUnit({
    required this.id,
    required this.title,
    required this.file,
    required this.groups,
    this.requires,
  });

  final String id;
  final String title;
  final String file;
  final List<String> groups;
  final String? requires;
}

const List<KanaUnit> _jaKanaUnits = [
  KanaUnit(
    id: 'hira_basic',
    title: 'Hiragana básico',
    file: 'hiragana.json',
    groups: ['basic'],
  ),
  KanaUnit(
    id: 'hira_dakuten',
    title: 'Hiragana con dakuten',
    file: 'hiragana.json',
    groups: ['dakuten', 'handakuten'],
    requires: 'hira_basic',
  ),
  KanaUnit(
    id: 'hira_yoon',
    title: 'Hiragana con yōon y sokuon',
    file: 'hiragana_yoon.json',
    groups: ['yoon', 'sokuon'],
    requires: 'hira_dakuten',
  ),
  KanaUnit(
    id: 'kata_basic',
    title: 'Katakana básico',
    file: 'katakana.json',
    groups: ['basic'],
    requires: 'hira_dakuten',
  ),
  KanaUnit(
    id: 'kata_dakuten',
    title: 'Katakana con dakuten',
    file: 'katakana.json',
    groups: ['dakuten', 'handakuten'],
    requires: 'kata_basic',
  ),
  KanaUnit(
    id: 'kata_yoon',
    title: 'Katakana con yōon y sokuon',
    file: 'katakana_yoon.json',
    groups: ['yoon', 'sokuon'],
    requires: 'kata_dakuten',
  ),
];

const List<KanaUnit> _koKanaUnits = [
  KanaUnit(
    id: 'ko_vowels',
    title: 'Vocales',
    file: 'hangul.json',
    groups: ['vowels'],
  ),
  KanaUnit(
    id: 'ko_consonants',
    title: 'Consonantes básicas',
    file: 'hangul.json',
    groups: ['consonants'],
    requires: 'ko_vowels',
  ),
  KanaUnit(
    id: 'ko_tense',
    title: 'Consonantes dobles',
    file: 'hangul.json',
    groups: ['tense'],
    requires: 'ko_consonants',
  ),
];

// Unidades del idioma activo.
List<KanaUnit> get kanaUnits {
  switch (LanguageStore.instance.current.code) {
    case 'ko':
      return _koKanaUnits;
    default:
      return _jaKanaUnits;
  }
}
