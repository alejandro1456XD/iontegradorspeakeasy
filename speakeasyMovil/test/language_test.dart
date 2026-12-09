import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:speakeasy/core/language/app_language.dart';
import 'package:speakeasy/core/speech/japanese_match.dart';
import 'package:speakeasy/data/models/expression.dart';
import 'package:speakeasy/data/models/kana_character.dart';
import 'package:speakeasy/data/models/lesson_content.dart';

Object _read(String path) => jsonDecode(File(path).readAsStringSync());

void main() {
  tearDown(() async {
    await LanguageStore.instance.select(AppLanguage.ja);
  });

  test('el idioma por defecto es japonés', () {
    expect(LanguageStore.instance.current.code, 'ja');
    expect(kanaUnits.first.id, 'hira_basic');
  });

  test('al elegir coreano cambian las unidades y la normalización', () async {
    await LanguageStore.instance.select(AppLanguage.ko);
    expect(kanaUnits.first.id, 'ko_vowels');
    expect(normalizeText('안녕하세요?'), '안녕하세요');
    expect(bestMatch(['안녕하세요'], ['안녕하세요.']).score, 1.0);
    expect(bestMatch(['감사합니다'], ['안녕하세요']).score, lessThan(kPassSimilarity));
  });

  test('el chino todavía no se puede elegir', () async {
    await LanguageStore.instance.select(AppLanguage.zh);
    expect(LanguageStore.instance.current.code, 'ja');
  });

  test('las lecciones en coreano se leen con los modelos', () {
    for (final file in ['leccion_01.json', 'leccion_02.json']) {
      final json = _read('assets/content/ko/$file') as Map<String, dynamic>;
      final lesson = LessonContent.fromJson(json);
      expect(lesson.vocab, isNotEmpty);
      expect(lesson.dialogue, isNotEmpty);
      expect(lesson.exercises.map((e) => e.skill).toSet().length, 4);
    }
  });

  test('las expresiones en coreano se leen', () {
    final json = _read('assets/content/ko/expresiones_01.json') as Map<String, dynamic>;
    final list = (json['expressions'] as List)
        .map((e) => Expression.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(list, isNotEmpty);
  });

  test('cada unidad de hangul tiene romanizaciones distintas', () {
    final json = _read('assets/content/ko/kana/hangul.json') as Map<String, dynamic>;
    final set = KanaSet.fromJson(json);
    final groups = set.characters.map((c) => c.group).toSet();
    expect(groups, {'vowels', 'consonants', 'tense'});
    final romaji = set.characters.map((c) => c.romaji).toList();
    expect(romaji.toSet().length, romaji.length);
  });
}
