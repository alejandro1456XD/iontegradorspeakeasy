import 'target_text.dart';

class StoryLine {
  const StoryLine({required this.ja, required this.romaji, required this.es});

  final String ja;
  final String romaji;
  final String es;

  factory StoryLine.fromJson(Map<String, dynamic> json) {
    return StoryLine(
      ja: targetText(json),
      romaji: json['romaji'] as String,
      es: json['es'] as String,
    );
  }
}

class StoryQuestion {
  const StoryQuestion({
    required this.text,
    required this.options,
    required this.answer,
  });

  final String text;
  final List<String> options;
  final int answer;

  factory StoryQuestion.fromJson(Map<String, dynamic> json) {
    return StoryQuestion(
      text: json['text'] as String,
      options: List<String>.from(json['options'] as List),
      answer: json['answer'] as int,
    );
  }
}

class Story {
  const Story({
    required this.id,
    required this.title,
    required this.requiresUnit,
    required this.lines,
    required this.questions,
  });

  final String id;
  final String title;
  final String requiresUnit;
  final List<StoryLine> lines;
  final List<StoryQuestion> questions;

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'] as String,
      title: json['title'] as String,
      requiresUnit: json['requiresUnit'] as String,
      lines: (json['lines'] as List)
          .map((e) => StoryLine.fromJson(e as Map<String, dynamic>))
          .toList(),
      questions: (json['questions'] as List)
          .map((e) => StoryQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
