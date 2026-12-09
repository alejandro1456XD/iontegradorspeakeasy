import 'target_text.dart';

class GrammarExample {
  const GrammarExample({
    required this.ja,
    required this.romaji,
    required this.es,
  });

  final String ja;
  final String romaji;
  final String es;

  factory GrammarExample.fromJson(Map<String, dynamic> json) {
    return GrammarExample(
      ja: targetText(json),
      romaji: json['romaji'] as String,
      es: json['es'] as String,
    );
  }
}

class GrammarPoint {
  const GrammarPoint({
    required this.title,
    required this.explanation,
    required this.examples,
  });

  final String title;
  final String explanation;
  final List<GrammarExample> examples;

  factory GrammarPoint.fromJson(Map<String, dynamic> json) {
    return GrammarPoint(
      title: json['title'] as String,
      explanation: json['explanation'] as String,
      examples: (json['examples'] as List)
          .map((e) => GrammarExample.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

List<String> _strings(dynamic value) {
  return List<String>.from((value as List?) ?? const []);
}

class TheoryExample {
  const TheoryExample({
    required this.ja,
    required this.romaji,
    required this.es,
    this.correct = true,
    this.note,
  });

  final String ja;
  final String romaji;
  final String es;
  final bool correct;
  final String? note;

  factory TheoryExample.fromJson(Map<String, dynamic> json) {
    return TheoryExample(
      ja: targetText(json),
      romaji: json['romaji'] as String,
      es: json['es'] as String,
      correct: (json['correct'] as bool?) ?? true,
      note: json['note'] as String?,
    );
  }
}

class TheoryBlock {
  const TheoryBlock({
    required this.title,
    required this.purpose,
    this.pattern,
    this.uses = const [],
    this.avoid = const [],
    this.mistakes = const [],
    this.compareEs,
    this.tip,
    this.examples = const [],
    this.check = const [],
  });

  final String title;
  final String purpose;
  final String? pattern;
  final List<String> uses;
  final List<String> avoid;
  final List<String> mistakes;
  final String? compareEs;
  final String? tip;
  final List<TheoryExample> examples;
  final List<Exercise> check;

  factory TheoryBlock.fromJson(Map<String, dynamic> json) {
    return TheoryBlock(
      title: json['title'] as String,
      purpose: json['purpose'] as String,
      pattern: json['pattern'] as String?,
      uses: _strings(json['uses']),
      avoid: _strings(json['avoid']),
      mistakes: _strings(json['mistakes']),
      compareEs: json['compareEs'] as String?,
      tip: json['tip'] as String?,
      examples: ((json['examples'] as List?) ?? const [])
          .map((e) => TheoryExample.fromJson(e as Map<String, dynamic>))
          .toList(),
      check: ((json['check'] as List?) ?? const [])
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class KanjiItem {
  const KanjiItem({
    required this.char,
    required this.meaning,
    required this.onyomi,
    required this.kunyomi,
    required this.word,
    required this.wordReading,
    required this.wordMeaning,
  });

  final String char;
  final String meaning;
  final String onyomi;
  final String kunyomi;
  final String word;
  final String wordReading;
  final String wordMeaning;

  factory KanjiItem.fromJson(Map<String, dynamic> json) {
    return KanjiItem(
      char: json['char'] as String,
      meaning: json['meaning'] as String,
      onyomi: json['onyomi'] as String,
      kunyomi: json['kunyomi'] as String,
      word: json['word'] as String,
      wordReading: json['wordReading'] as String,
      wordMeaning: json['wordMeaning'] as String,
    );
  }
}

class VocabItem {
  const VocabItem({
    required this.ja,
    required this.romaji,
    required this.es,
    required this.usage,
  });

  final String ja;
  final String romaji;
  final String es;
  final String usage;

  factory VocabItem.fromJson(Map<String, dynamic> json) {
    return VocabItem(
      ja: targetText(json),
      romaji: json['romaji'] as String,
      es: json['es'] as String,
      usage: json['usage'] as String,
    );
  }
}

class DialogueLine {
  const DialogueLine({
    required this.speaker,
    required this.ja,
    required this.romaji,
    required this.es,
    this.scene,
  });

  final String speaker;
  final String ja;
  final String romaji;
  final String es;
  final String? scene;

  factory DialogueLine.fromJson(Map<String, dynamic> json) {
    return DialogueLine(
      speaker: json['speaker'] as String,
      ja: targetText(json),
      romaji: json['romaji'] as String,
      es: json['es'] as String,
      scene: json['scene'] as String?,
    );
  }
}

enum Skill { read, write, listen, speak }

extension SkillLabel on Skill {
  String get label {
    switch (this) {
      case Skill.read:
        return 'Leer';
      case Skill.write:
        return 'Escribir';
      case Skill.listen:
        return 'Escuchar';
      case Skill.speak:
        return 'Hablar';
    }
  }
}

enum ExerciseType { choice, romaji, tiles, speak, listen, write }

class Exercise {
  const Exercise({
    required this.type,
    required this.skill,
    this.question,
    this.passage,
    this.prompt,
    this.audio,
    this.hint,
    this.options = const [],
    this.tiles = const [],
    this.answerIndex,
    this.answerText,
    this.answerTiles = const [],
    this.accepted = const [],
    this.romaji,
    this.translation,
  });

  final ExerciseType type;
  final Skill skill;
  final String? question;
  final String? passage;
  final String? prompt;
  final String? audio;
  final String? hint;
  final List<String> options;
  final List<String> tiles;
  final int? answerIndex;
  final String? answerText;
  final List<String> answerTiles;
  final List<String> accepted;
  final String? romaji;
  final String? translation;

  static Skill _defaultSkill(ExerciseType type) {
    switch (type) {
      case ExerciseType.choice:
        return Skill.read;
      case ExerciseType.romaji:
      case ExerciseType.tiles:
      case ExerciseType.write:
        return Skill.write;
      case ExerciseType.speak:
        return Skill.speak;
      case ExerciseType.listen:
        return Skill.listen;
    }
  }

  // Usa el campo "skill" del JSON si existe; si no, el valor por defecto del tipo.
  static Skill _skillOf(Map<String, dynamic> json, ExerciseType type) {
    final name = json['skill'] as String?;
    for (final skill in Skill.values) {
      if (skill.name == name) return skill;
    }
    return _defaultSkill(type);
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;

    switch (type) {
      case 'choice':
        return Exercise(
          type: ExerciseType.choice,
          skill: _skillOf(json, ExerciseType.choice),
          question: json['question'] as String,
          passage: json['passage'] as String?,
          options: List<String>.from(json['options'] as List),
          answerIndex: json['answer'] as int,
        );
      case 'listen':
        return Exercise(
          type: ExerciseType.listen,
          skill: _skillOf(json, ExerciseType.listen),
          audio: json['audio'] as String,
          question: json['question'] as String?,
          options: List<String>.from(json['options'] as List),
          answerIndex: json['answer'] as int,
        );
      case 'romaji':
        return Exercise(
          type: ExerciseType.romaji,
          skill: _skillOf(json, ExerciseType.romaji),
          prompt: json['prompt'] as String,
          answerText: json['answer'] as String,
        );
      case 'write':
        return Exercise(
          type: ExerciseType.write,
          skill: _skillOf(json, ExerciseType.write),
          prompt: json['prompt'] as String,
          audio: json['audio'] as String?,
          hint: json['hint'] as String?,
          accepted: List<String>.from(json['accept'] as List),
        );
      case 'tiles':
        return Exercise(
          type: ExerciseType.tiles,
          skill: _skillOf(json, ExerciseType.tiles),
          prompt: json['prompt'] as String,
          tiles: List<String>.from(json['tiles'] as List),
          answerTiles: List<String>.from(json['answer'] as List),
        );
      case 'speak':
        return Exercise(
          type: ExerciseType.speak,
          skill: _skillOf(json, ExerciseType.speak),
          prompt: targetText(json),
          romaji: json['romaji'] as String,
          translation: json['es'] as String,
        );
      default:
        throw FormatException('Tipo de ejercicio desconocido: $type');
    }
  }
}

class LessonContent {
  const LessonContent({
    required this.lessonId,
    required this.title,
    required this.grammar,
    required this.vocab,
    required this.dialogue,
    required this.exercises,
    this.theory = const [],
    this.kanji = const [],
  });

  final String lessonId;
  final String title;
  final List<GrammarPoint> grammar;
  final List<VocabItem> vocab;
  final List<DialogueLine> dialogue;
  final List<Exercise> exercises;
  final List<TheoryBlock> theory;
  final List<KanjiItem> kanji;

  factory LessonContent.fromJson(Map<String, dynamic> json) {
    return LessonContent(
      lessonId: json['lessonId'] as String,
      title: json['title'] as String,
      grammar: ((json['grammar'] as List?) ?? const [])
          .map((e) => GrammarPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      vocab: (json['vocab'] as List)
          .map((e) => VocabItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      dialogue: (json['dialogue'] as List)
          .map((e) => DialogueLine.fromJson(e as Map<String, dynamic>))
          .toList(),
      exercises: (json['exercises'] as List)
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList(),
      theory: ((json['theory'] as List?) ?? const [])
          .map((e) => TheoryBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      kanji: ((json['kanji'] as List?) ?? const [])
          .map((e) => KanjiItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
