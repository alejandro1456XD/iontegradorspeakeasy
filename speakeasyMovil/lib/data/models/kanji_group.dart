import 'lesson_content.dart';

class KanjiGroup {
  const KanjiGroup({required this.title, required this.kanji});

  final String title;
  final List<KanjiItem> kanji;

  factory KanjiGroup.fromJson(Map<String, dynamic> json) {
    return KanjiGroup(
      title: json['title'] as String,
      kanji: (json['kanji'] as List)
          .map((e) => KanjiItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}