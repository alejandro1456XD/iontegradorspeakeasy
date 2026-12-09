import 'target_text.dart';

class Example {
  const Example({required this.ja, required this.es});

  final String ja;
  final String es;

  factory Example.fromJson(Map<String, dynamic> json) {
    return Example(
      ja: targetText(json),
      es: json['es'] as String,
    );
  }
}

class Expression {
  const Expression({
    required this.id,
    required this.phrase,
    required this.reading,
    required this.romaji,
    required this.literal,
    required this.meaning,
    required this.register,
    required this.useWhen,
    required this.avoidWith,
    required this.example,
  });

  final String id;
  final String phrase;
  final String reading;
  final String romaji;
  final String literal;
  final String meaning;
  final String register;
  final String useWhen;
  final List<String> avoidWith;
  final Example example;

  factory Expression.fromJson(Map<String, dynamic> json) {
    return Expression(
      id: json['id'] as String,
      phrase: json['phrase'] as String,
      reading: json['reading'] as String,
      romaji: json['romaji'] as String,
      literal: json['literal'] as String,
      meaning: json['meaning'] as String,
      register: json['register'] as String,
      useWhen: json['useWhen'] as String,
      avoidWith: List<String>.from(json['avoidWith'] as List),
      example: Example.fromJson(json['example'] as Map<String, dynamic>),
    );
  }
}
