import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/language/app_language.dart';
import 'models/expression.dart';
import 'models/kana_character.dart';
import 'models/kanji_group.dart';
import 'models/lesson_content.dart';
import 'models/story.dart';
import 'models/theory_topic.dart';

class ContentRepository {
  const ContentRepository();

  // Carpeta del idioma activo.
  String get _dir => 'assets/content/${LanguageStore.instance.current.code}';

  // Caché compartida: cada archivo se lee y se decodifica una sola vez.
  static final Map<String, Object> _cache = {};

  Future<T> _cached<T>(String path, T Function(dynamic json) parse) {
    final cached = _cache[path];
    if (cached is Future<T>) return cached;

    final future = rootBundle
        .loadString(path)
        .then((raw) => parse(jsonDecode(raw)));
    _cache[path] = future;
    return future;
  }

  Future<List<Expression>> loadExpressions(String lang, String file) {
    return _cached<List<Expression>>(
      'assets/content/$lang/$file',
      (json) => (json['expressions'] as List)
          .map((e) => Expression.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<KanaSet> loadKana(String file) {
    return _cached<KanaSet>(
      '$_dir/kana/$file',
      (json) => KanaSet.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<List<Story>> loadStories() {
    final file = LanguageStore.instance.current.storiesFile;
    if (file == null) return Future.value(const <Story>[]);
    return _cached<List<Story>>(
      '$_dir/$file',
      (json) => (json['stories'] as List)
          .map((e) => Story.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<LessonContent> loadLessonContent(String file) {
    return _cached<LessonContent>(
      '$_dir/$file',
      (json) => LessonContent.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<List<KanjiGroup>> loadKanjiGroups(String file) {
    return _cached<List<KanjiGroup>>(
      '$_dir/$file',
      (json) => (json['groups'] as List)
          .map((e) => KanjiGroup.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // Banco de preguntas propio de la evaluación ("eval_" + archivo de la lección).
  // Devuelve null si la lección no tiene uno.
  Future<List<Exercise>?> loadEvaluationExercises(String lessonFile) async {
    final path = '$_dir/eval_$lessonFile';
    try {
      return await _cached<List<Exercise>>(
        path,
        (json) => (json['exercises'] as List)
            .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      _cache.remove(path);
      return null;
    }
  }

  Future<List<TheoryTopic>> loadTheoryIndex() {
    return _cached<List<TheoryTopic>>(
      '$_dir/teoria/indice.json',
      (json) => (json['topics'] as List)
          .map((e) => TheoryTopic.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<TheoryBlock>> loadTheoryBlocks(String file) {
    return _cached<List<TheoryBlock>>(
      '$_dir/teoria/$file',
      (json) => (json['blocks'] as List)
          .map((e) => TheoryBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
